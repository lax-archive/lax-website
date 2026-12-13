/** Host-only proof composition. The public renderer only reads verified files.
 * Use sealed kernel declarations, never submission code/native initializers. */
import { createHash } from "node:crypto";
import { execFile } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { promisify } from "node:util";
import { setTimeout as delay } from "node:timers/promises";
import { fileURLToPath } from "node:url";
import { deflateRawSync } from "node:zlib";
import { captureFiles, captureMember, captureOffsets } from "./references.js";
import { downloadBlob } from "./papers.js";
import type { SiteModel } from "./sitegen/model.js";
import { nameParts } from "./sitegen/lean-source.js";
import {
  proofGroups, proofCacheFile, readProofExport,
  PROOF_EXPORT_VERSION, type ProofExportInput,
} from "./sitegen/proof-exports.js";

const run = promisify(execFile);
const scripts = fileURLToPath(new URL("../scripts/", import.meta.url));
const compiledMember = /^(?:concepts|proofs)\/lib\/(.+\.olean(?:\.(?:server|private))?)$/;
const sha256 = (data: Buffer | string) => createHash("sha256").update(data).digest("hex");
const codecSource = () => fs.readFileSync(path.join(scripts, "proof-unpack.lean"), "utf8") + "\n" +
  fs.readFileSync(path.join(scripts, "proof-codec.lean"), "utf8").replace(/^import Lean\s*/, "");
const moduleFromPath = (file: string) => file.split("/").map(part =>
  nameParts(part).length === 1 && nameParts(part)[0] === part ? part : `«${part}»`).join(".");

// This directory is restored from earlier website builds. Avoid re-uploading
// obsolete proof formats and superseded captures in every CI checkpoint.
export function pruneProofCache(model: SiteModel, cache: string): void {
  const directory = path.join(cache, "proofs");
  if (!fs.existsSync(directory)) return;
  const keep = new Set<string>();
  for (const input of proofGroups(model).flat()) {
    try {
      const record = JSON.parse(fs.readFileSync(proofCacheFile(cache, input.input, "json"), "utf8"));
      if (record.input !== input.input || record.version !== PROOF_EXPORT_VERSION) continue;
      keep.add(input.input + ".json");
      keep.add(record.digest + ".lean");
    } catch { /* No usable cache entry for this root. */ }
  }
  for (const name of fs.readdirSync(directory)) {
    if (/^[a-f0-9]{64}\.(?:json|lean)$/.test(name) && !keep.has(name)) fs.unlinkSync(path.join(directory, name));
  }
}

export function missingProofExports(model: SiteModel, cache: string, version: string): ProofExportInput[] {
  const verified = new Set<string>();
  return proofGroups(model).flatMap(group => {
    if (group[0]!.version !== version) return [];
    try { for (const input of group) readProofExport(cache, input, verified); return []; }
    catch { return group; }
  });
}

interface Options { lean: string; work: string; log?: (message: string) => void }
interface Prepared {
  inputs: ProofExportInput[];
  libraries: string;
  script: string;
  runner: string;
  imports: Map<string, string[]>;
  mathlibImports: string[];
}

function leanEnv(lean: string, leanPath?: string): NodeJS.ProcessEnv {
  return { ...process.env, PATH: `${path.dirname(lean)}${path.delimiter}${process.env.PATH}`,
    ...(leanPath === undefined ? {} : { LEAN_PATH: leanPath }) };
}

// A cold build needs thousands of ranges. Retry transient registry errors
// with a fresh token. Header and checksum failures are never retried.
async function captureRange(blob: string, start: number, end: number, log: Options["log"]): Promise<Buffer> {
  for (let attempt = 0; ; attempt++) {
    try { return await downloadBlob(blob, fetch, { start, end }); }
    catch (error) {
      const transient = error instanceof Error && (error.name === "TimeoutError" ||
        /fetch failed|terminated|HTTP (?:408|429|5\d\d)\b/.test(error.message));
      if (!transient || attempt >= 3) throw error;
      const seconds = 2 ** (attempt + 1);
      log?.(`temporary registry error fetching bytes ${start}–${end}, retrying in ${seconds}s`);
      await delay(seconds * 1000);
    }
  }
}

/** Fetch only compiled Lean data; validate the manifest, tar header and SHA-256
 * before writing. Large members use bounded range requests. No tar extraction,
 * executable files, native libraries or captured initialization code. */
export async function prepareProofInputs(model: SiteModel, inputs: ProofExportInput[], options: Options): Promise<Prepared> {
  const libraries = path.join(options.work, "captured");
  fs.mkdirSync(libraries, { recursive: true });
  const script = path.join(options.work, "Export.lean");
  fs.writeFileSync(script, codecSource() + "\n" + fs.readFileSync(path.join(scripts, "proof-export.lean"), "utf8"));
  // Compile the trusted website helper once. Interpreting its term traversal
  // and decompression loops separately for thousands of exports is too slow.
  const c = path.join(options.work, "Export.c"), runner = path.join(options.work, "proof-export");
  options.log?.("compiling the complete-proof exporter");
  await run(options.lean, ["-c", c, script], {
    cwd: options.work, env: leanEnv(options.lean, ""), timeout: 5 * 60_000, maxBuffer: 8 * 1024 * 1024,
  });
  await run(path.join(path.dirname(options.lean), "leanc"), ["-O2", "-o", runner, c], {
    cwd: options.work, env: leanEnv(options.lean, ""), timeout: 5 * 60_000, maxBuffer: 8 * 1024 * 1024,
  });
  const byModule = new Map<string, string>();
  for (const id of [...new Set(inputs.flatMap(input => input.submissions))].sort()) {
    const capture = model.submissionById.get(id)!.output!.capture!;
    const files = captureFiles(capture), offsets = captureOffsets(files);
    const wanted = [...files.values()].filter(file => compiledMember.test(file.path));
    options.log?.(`${id}: fetching ${wanted.length} sealed proof/concept artifacts`);
    const missing = [];
    for (const file of wanted) {
      const relative = compiledMember.exec(file.path)![1]!;
      const destination = path.join(libraries, relative);
      if (relative.endsWith(".olean")) byModule.set(moduleFromPath(relative.slice(0, -6)), destination);
      if (fs.existsSync(destination)) {
        if (sha256(fs.readFileSync(destination)) !== file.sha256) throw new Error(`conflicting captured module ${relative}`);
        continue;
      }
      missing.push({file, destination, start: offsets.get(file.path)!});
    }
    missing.sort((a, b) => a.start - b.start);
    for (let index = 0; index < missing.length;) {
      const first = missing[index++]!;
      let end = first.start + 512 + first.file.bytes;
      const group = [first];
      while (index < missing.length) {
        const next = missing[index]!;
        const nextEnd = next.start + 512 + next.file.bytes;
        if (next.start - end > 64 * 1024 || nextEnd - first.start > 16 * 1024 * 1024) break;
        group.push(next); end = nextEnd; index++;
      }
      const parts: Buffer[] = [];
      for (let offset = first.start; offset < end; offset += 16 * 1024 * 1024) {
        parts.push(await captureRange(capture.registryBlob!, offset,
          Math.min(offset + 16 * 1024 * 1024, end) - 1, options.log));
      }
      const bytes = Buffer.concat(parts);
      for (const entry of group) {
        const offset = entry.start - first.start;
        const member = captureMember(bytes.subarray(offset, offset + 512 + entry.file.bytes), entry.file);
        fs.mkdirSync(path.dirname(entry.destination), { recursive: true });
        fs.writeFileSync(entry.destination, member);
      }
    }
  }
  const request = path.join(options.work, "imports.json"), paths = [...byModule.values()];
  const scanned = new Map<string, string[]>();
  for (let start = 0; start < paths.length; start += 32) {
    fs.writeFileSync(request, JSON.stringify(paths.slice(start, start + 32)));
    const { stdout } = await run(runner, ["--imports", request], {
      cwd: options.work, env: leanEnv(options.lean, ""), timeout: 10 * 60_000, maxBuffer: 16 * 1024 * 1024,
    });
    for (const [file, names] of JSON.parse(stdout) as [string, string[]][]) scanned.set(file, names);
  }
  const imports = new Map([...byModule].map(([name, file]) => [name, scanned.get(file)!]));
  const mathlibImports = [...new Set([...imports.values()].flat().filter(name => name === "Mathlib" || name.startsWith("Mathlib.")))].sort();
  return { inputs, libraries, script, runner, imports, mathlibImports };
}

function proofModule(file: string): string {
  if (!/^proofs\/.+\.lean$/.test(file)) throw new Error(`invalid proof path: ${file}`);
  return moduleFromPath(file.slice(7, -5));
}

// Keep small proofs separate from large developments. Estimate the work
// from the transitive compiled imports, then group similarly sized roots of
// the same submission. All grouping is independent of the current cache.
function bundles(prepared: Prepared): ProofExportInput[][] {
  const sizes = new Map<string, number>();
  const groups = new Map<string, ProofExportInput[]>();
  for (const input of prepared.inputs) {
    const seen = new Set<string>();
    let weight = 0;
    const visit = (name: string) => {
      if (seen.has(name) || !prepared.imports.has(name)) return;
      seen.add(name);
      let size = sizes.get(name);
      if (size === undefined) {
        const file = path.join(prepared.libraries, ...nameParts(name)) + ".olean";
        size = fs.statSync(file).size;
        sizes.set(name, size);
      }
      weight += size;
      prepared.imports.get(name)!.forEach(visit);
    };
    input.selected.forEach(item => visit(proofModule(item.proof.path)));
    const band = Math.max(0, Math.floor(Math.log2(weight / (512 * 1024)) / 2));
    const key = [input.home, ...input.submissions, band].join(" ");
    const group = groups.get(key) ?? [];
    group.push(input);
    groups.set(key, group);
  }
  return [...groups.values()];
}

function sourceFile(inputs: ProofExportInput[], imports: string[], packed: string, bytes: number): string {
  const first = inputs[0]!;
  const codec = codecSource().replace(/^import Lean\s*/, "");
  const comment = (text: string) => text.replace(/[\r\n\u2028\u2029]+/g, "\n-- ");
  const index = inputs.map(input => `-- ${comment(input.statement)}  ←  ${comment(input.proof)}`).join("\n");
  const checks = inputs.map(input => `#check ${nameParts(input.statement).map(part => `«${part}»`).join(".")}`);
  return `-- Lax complete proof${inputs.length === 1 ? "" : "s"}\n-- Lean: ${first.version}\n-- Mathlib: ${first.revision}\n` +
    `-- Includes all supporting Lax proofs and definitions.\n` +
    `-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.\n` +
    `-- Statements and their selected proofs\n${index}\n\n` +
    imports.map(module => `import ${module}`).join("\n") + "\n\n" +
    `set_option maxHeartbeats 0\nset_option maxRecDepth 1000000\nset_option Elab.async false\n\n${codec}\n` +
    `run_elab do\n  let data ← Lean.ofExcept <| LaxProofExport.unpack r#"\n${packed.match(/.{1,120}/g)!.join("\n")}\n"# ${bytes}\n` +
    `  let declarations ← Lean.ofExcept <| LaxProofExport.decode data\n` +
    `  for declaration in declarations do\n    Lean.addDecl declaration\n\n` +
    `-- Theorems with no remaining Lax axioms\n${checks.join("\n")}\n`;
}

export async function prepareProofExports(prepared: Prepared, options: Options & { packages: string; cache: string }): Promise<void> {
  const libraries = fs.readdirSync(options.packages).sort().map(name => path.join(options.packages, name, ".lake/build/lib/lean"));
  const env = leanEnv(options.lean, [prepared.libraries, ...libraries].join(path.delimiter));
  const checkEnv = leanEnv(options.lean, libraries.join(path.delimiter));
  fs.mkdirSync(path.join(options.cache, "proofs"), { recursive: true });
  const request = path.join(options.work, "request.json");
  const archiveModules = [...prepared.imports.keys()].sort().map(nameParts);
  const output = path.join(options.work, "declarations.bin");
  const file = output + ".base64";
  const execute = async (args: string[], environment: NodeJS.ProcessEnv) => {
    const { stdout, stderr } = await run(prepared.runner, args, {
      cwd: options.work, env: environment, timeout: 45 * 60_000, maxBuffer: 8 * 1024 * 1024,
    });
    if (/PANIC|\berror:/.test(stdout + stderr)) throw new Error(`Lean proof error: ${stdout}${stderr}`);
  };
  let completed = 0, bytes = 0, largest = 0, lastReport = 0;
  const pending = bundles(prepared);
  while (pending.length) {
    const inputs = pending.shift()!;
    const first = inputs[0]!;
    options.log?.(`complete proofs ${completed + 1}–${completed + inputs.length}/${prepared.inputs.length}: ${first.statement}`);
    const selected = [...new Set(inputs.flatMap(i => i.selected))];
    const modules = [...new Set([...inputs.flatMap(i => i.concepts), ...selected.map(item => proofModule(item.proof.path))])].sort();
    const roots = inputs.map(i => nameParts(i.statement));
    const witnesses = selected.map(({ proof }) => ({ statement: nameParts(proof.conclusion), proof: nameParts(proof.id) }));
    fs.writeFileSync(request, JSON.stringify([{ roots, modules: modules.map(nameParts), archiveModules, witnesses, output }]));
    try {
      await execute([request], env);
      const imports: unknown = JSON.parse(fs.readFileSync(`${output}.imports.json`, "utf8"));
      if (!Array.isArray(imports) || imports.some(name => typeof name !== "string" || !name || prepared.imports.has(name)))
        throw new Error("complete proof tried to retain an archive import");
      const data = fs.readFileSync(output);
      const text = deflateRawSync(data, { level: 6 }).toString("base64");
      // Split unusually large collections when doing so can reduce their
      // size. A single theorem must always retain its entire proof.
      if (text.length > 48 * 1024 * 1024 && inputs.length > 1) {
        const middle = Math.ceil(inputs.length / 2);
        pending.unshift(inputs.slice(0, middle), inputs.slice(middle));
        continue;
      }
      options.log?.(`checking ${inputs.length} theorem(s) from Lean/Mathlib (${text.length} encoded bytes)`);
      fs.writeFileSync(file, text);
      fs.writeFileSync(request, JSON.stringify([{ file, original: output, bytes: data.length, roots, baseModules: imports.map(nameParts) }]));
      await execute(["--check-proofs", request], checkEnv);
      if (!fs.existsSync(output + ".checked")) throw new Error("proof verification did not finish");
      const source = sourceFile(inputs, imports, text, data.length);
      const digest = sha256(source);
      fs.writeFileSync(proofCacheFile(options.cache, digest), source);
      for (const input of inputs) {
        fs.writeFileSync(proofCacheFile(options.cache, input.input, "json"), JSON.stringify({
          version: PROOF_EXPORT_VERSION, input: input.input, statement: input.statement, proof: input.proof, digest,
        }) + "\n");
      }
      completed += inputs.length;
      bytes += Buffer.byteLength(source);
      largest = Math.max(largest, Buffer.byteLength(source));
      if (!pending.length || completed - lastReport >= 400) {
        lastReport = completed;
        options.log?.(`${process.env.GITHUB_ACTIONS === "true" ? "::notice::" : ""}${first.version}: checked ${completed}/${prepared.inputs.length} proofs, ${Math.ceil(bytes / 1048576)} MiB, largest file ${Math.ceil(largest / 1048576)} MiB`);
      }
    } catch (cause) {
      throw new Error(`complete-proof export failed in the group starting at ${first.statement}`, { cause });
    } finally {
      for (const name of [file, output, output + ".imports.json", output + ".checked"]) fs.rmSync(name, { force: true });
    }
  }
}

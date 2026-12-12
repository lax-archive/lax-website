/** Host-only proof composition. The public renderer only reads verified files.
 * Use sealed kernel declarations, never submission code/native initializers. */
import { createHash } from "node:crypto";
import { execFile } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { promisify } from "node:util";
import { fileURLToPath } from "node:url";
import { deflateRawSync } from "node:zlib";
import { captureFiles, captureMember, captureOffsets } from "./references.js";
import { downloadBlob } from "./papers.js";
import type { SiteModel } from "./sitegen/model.js";
import { nameParts } from "./sitegen/lean-source.js";
import {
  groundedProofs, proofExportInput, proofCacheFile, readProofExport,
  PROOF_EXPORT_VERSION, type ProofExportInput,
} from "./sitegen/proof-exports.js";

const run = promisify(execFile);
const scripts = fileURLToPath(new URL("../scripts/", import.meta.url));
const compiledMember = /^(?:concepts|proofs)\/lib\/(.+\.olean(?:\.(?:server|private))?)$/;
const sha256 = (data: Buffer | string) => createHash("sha256").update(data).digest("hex");
const codecSource = () => fs.readFileSync(path.join(scripts, "proof-unpack.lean"), "utf8") + "\n" +
  fs.readFileSync(path.join(scripts, "proof-codec.lean"), "utf8").replace(/^import Lean\s*/, "");
const moduleKey = (name: string) => JSON.stringify(nameParts(name));
const moduleFromPath = (file: string) => file.split("/").map(part =>
  nameParts(part).length === 1 && nameParts(part)[0] === part ? part : `«${part}»`).join(".");

export function missingProofExports(model: SiteModel, cache: string, version: string): ProofExportInput[] {
  return [...groundedProofs(model).keys()].sort().flatMap(statement => {
    if (model.statementHome.get(statement)!.output.manifest.leanVersion !== version) return [];
    const input = proofExportInput(model, statement);
    if (!input) return [];
    try { readProofExport(cache, input); return []; } catch { return [input]; }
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
        parts.push(await downloadBlob(capture.registryBlob!, fetch, {
          start: offset, end: Math.min(offset + 16 * 1024 * 1024, end) - 1,
        }));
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

function baseImports(prepared: Prepared, modules: string[]): string[] {
  const known = new Map([...prepared.imports].map(([name, imports]) => [moduleKey(name), imports]));
  const seen = new Set<string>(), external = new Set(["Lean"]);
  const visit = (name: string) => {
    if (seen.has(name)) return;
    seen.add(name);
    const dependencies = known.get(moduleKey(name));
    if (dependencies) dependencies.forEach(visit);
    else if (/^Lax\d+(?:Proofs)?(?:\.|$)/.test(name)) throw new Error(`missing captured module ${name}`);
    else external.add(name);
  };
  modules.forEach(visit);
  return [...external].sort();
}

/** Standalone Lean source with a small transparent term decoder. Adding the
 * decoded declarations uses Lean's kernel; no axiom/sorry escape hatch exists. */
function sourceFile(input: ProofExportInput, imports: string[], packed: string, bytes: number): string {
  const identifier = nameParts(input.statement).map(part => `«${part}»`).join(".");
  const codec = codecSource().replace(/^import Lean\s*/, "");
  const comment = (text: string) => text.replace(/[\r\n\u2028\u2029]+/g, "\n-- ");
  return `-- Lax complete proof: ${comment(input.statement)}\n-- Lean: ${comment(input.version)}\n-- Mathlib: ${comment(input.revision)}\n` +
    `-- Selected proof: ${comment(input.proof)}\n` +
    `-- Includes all supporting Lax proofs and definitions.\n` +
    `-- The encoded kernel terms below are checked by Lean; they are not tactic scripts.\n\n` +
    imports.map(module => `import ${module}`).join("\n") + "\n\n" +
    `set_option maxHeartbeats 0\nset_option maxRecDepth 1000000\nset_option Elab.async false\n\n${codec}\n` +
    `run_elab do\n  let text ← Lean.ofExcept <| LaxProofExport.unpack r#"\n${packed.match(/.{1,120}/g)!.join("\n")}\n"# ${bytes}\n` +
    `  let data ← Lean.ofExcept <| Lean.Json.parse text\n` +
    `  let declarations ← Lean.ofExcept <| LaxProofExport.decode data\n` +
    `  for declaration in declarations do\n    Lean.addDecl declaration\n\n` +
    `-- The original statement is now a theorem, with no remaining Lax axioms.\n#check ${identifier}\n`;
}

export async function prepareProofExports(prepared: Prepared, options: Options & { packages: string; cache: string }): Promise<void> {
  const libraries = fs.readdirSync(options.packages).sort().map(name => path.join(options.packages, name, ".lake/build/lib/lean"));
  const env = leanEnv(options.lean, [prepared.libraries, ...libraries].join(path.delimiter));
  const checkEnv = leanEnv(options.lean, libraries.join(path.delimiter));
  fs.mkdirSync(path.join(options.cache, "proofs"), { recursive: true });
  // Reuse imported environments for a bounded batch of related statements,
  // then release the process. A new kernel environment still checks each file.
  const groups = new Map<string, ProofExportInput[]>();
  for (const input of prepared.inputs) {
    const key = input.submissions.join(" ");
    groups.set(key, [...(groups.get(key) ?? []), input]);
  }
  let completed = 0;
  for (const group of groups.values()) for (let start = 0; start < group.length; start += 32) {
    const batch = group.slice(start, start + 32);
    options.log?.(`complete proofs ${completed + 1}–${completed + batch.length}/${prepared.inputs.length}: ${batch[0]!.statement}`);
    const request = path.join(options.work, "request.json");
    const requests = batch.map(input => {
      const modules = [...new Set([...input.concepts, ...input.selected.map(item => proofModule(item.proof.path))])].sort();
      return { root: nameParts(input.statement), modules, baseModules: baseImports(prepared, modules),
        archiveModules: [...prepared.imports.keys()].sort(),
        witnesses: input.selected.map(({ proof }) => ({ statement: nameParts(proof.conclusion), proof: nameParts(proof.id) })),
        output: path.join(options.work, `${input.input}.json`) };
    });
    for (const entry of requests) {
      fs.rmSync(entry.output, { force: true });
      fs.rmSync(`${entry.output}.checked`, { force: true });
      fs.rmSync(`${entry.output}.imports.json`, { force: true });
    }
    fs.writeFileSync(request, JSON.stringify(requests.map(entry => ({ ...entry,
      modules: entry.modules.map(nameParts), baseModules: entry.baseModules.map(nameParts),
      archiveModules: entry.archiveModules.map(nameParts),
    }))));
    let failure: unknown;
    try {
      const { stdout, stderr } = await run(prepared.runner, [request], {
        cwd: options.work, env, timeout: 30 * 60_000, maxBuffer: 8 * 1024 * 1024,
      });
      if (/PANIC|\berror:/.test(stdout + stderr)) throw new Error(`Lean reported an export error: ${stdout}${stderr}`);
    } catch (cause) { failure = cause; }
    const packed = requests.map(entry => {
      if (!fs.existsSync(entry.output) || !fs.existsSync(`${entry.output}.imports.json`)) return undefined;
      const imports: unknown = JSON.parse(fs.readFileSync(`${entry.output}.imports.json`, "utf8"));
      if (!Array.isArray(imports) || imports.some(name => typeof name !== "string" || !name || prepared.imports.has(name)))
        throw new Error("complete proof tried to retain an archive import");
      entry.baseModules = imports;
      const data = fs.readFileSync(entry.output);
      const text = deflateRawSync(data, { level: 9 }).toString("base64");
      const file = `${entry.output}.base64`;
      fs.writeFileSync(file, text);
      return { file, original: entry.output, text, bytes: data.length };
    });
    // Check in a separate process without captured Lax modules. Share library
    // imports across a batch; Lean also checks every external reference against
    // the individual file's declared imports before checking its kernel terms.
    const packedRequest = path.join(options.work, "packed.json");
    const indices = requests.flatMap((_, index) => packed[index] ? [index] : []);
    const check = async (indices: number[]) => {
      options.log?.(`checking ${indices.length} complete proof(s) from Lean/Mathlib: ${batch[indices[0]!]!.statement}`);
      fs.writeFileSync(packedRequest, JSON.stringify(indices.map(index => ({
        file: packed[index]!.file, original: packed[index]!.original, bytes: packed[index]!.bytes,
        root: requests[index]!.root, baseModules: requests[index]!.baseModules.map(nameParts),
      }))));
      const { stdout, stderr } = await run(prepared.runner, ["--check-proofs", packedRequest], {
        cwd: options.work, env: checkEnv, timeout: 30 * 60_000, maxBuffer: 8 * 1024 * 1024,
      });
      if (/PANIC|\berror:/.test(stdout + stderr)) throw new Error(`Lean reported a proof error: ${stdout}${stderr}`);
    };
    if (indices.length) try { await check(indices); }
    catch (cause) {
      if (indices.length === 1) failure ??= cause;
      else {
        // An unrelated library import can clash with an archive declaration.
        // Retry unfinished files with only their own imports, after releasing
        // the shared environment. This also preserves progress on a timeout.
        for (const index of indices) if (!fs.existsSync(`${requests[index]!.output}.checked`)) {
          try { await check([index]); }
          catch (cause) { failure ??= cause; break; }
        }
      }
    }
    for (const [index, input] of batch.entries()) {
      const output = requests[index]!.output;
      // Preserve finished, checked outputs if a later proof fails or times out.
      if (!fs.existsSync(`${output}.checked`)) continue;
      const data = packed[index]!;
      const source = sourceFile(input, requests[index]!.baseModules, data.text, data.bytes);
      const digest = sha256(source);
      fs.writeFileSync(proofCacheFile(options.cache, digest), source);
      fs.writeFileSync(proofCacheFile(options.cache, input.input, "json"), JSON.stringify({
        version: PROOF_EXPORT_VERSION, input: input.input, statement: input.statement, proof: input.proof, digest,
      }) + "\n");
      fs.rmSync(output);
      fs.rmSync(data.file);
      fs.rmSync(`${output}.checked`);
      fs.rmSync(`${output}.imports.json`);
      completed++;
    }
    if (failure) throw new Error(`complete-proof export failed in the batch starting at ${batch[0]!.statement}`, { cause: failure });
    for (const input of batch) readProofExport(options.cache, input);
  }
}

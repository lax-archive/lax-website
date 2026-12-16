import fs from "node:fs";
import path from "node:path";
import { createHash } from "node:crypto";
import { captureFiles, fetchCaptureMembers, sourceCachePath } from "../references.js";
import type { CaptureFile } from "../types.js";
import type { LocatedProof, SiteModel, SiteSubmission } from "./model.js";
import type { ProofIndex } from "./proof-source.js";

const compare = (a: string, b: string): number => a < b ? -1 : a > b ? 1 : 0;
const moduleOf = (path: string) => path.slice("proofs/".length, -5).replaceAll("/", ".");
const selections = new WeakMap<SiteModel, Map<string, LocatedProof>>();

function hasSources(submission: SiteSubmission): boolean {
  return submission.record.state !== "deleted" && !submission.output?.manifest.anonymous &&
    !!submission.output?.capture?.registryBlob && !!submission.output.capture.files;
}

/** Record a witness only after its assumptions have witnesses. In particular,
 * mutually dependent alternatives cannot introduce a cycle into a full proof. */
export function groundedProofs(model: SiteModel): Map<string, LocatedProof> {
  const cached = selections.get(model);
  if (cached) return cached;
  const witnesses = new Map<string, LocatedProof>();
  const candidates = [...model.proofHome.values()].sort((a, b) => compare(a.proof.id, b.proof.id));
  let changed = true;
  while (changed) {
    changed = false;
    for (const candidate of candidates) {
      const proof = candidate.proof;
      if (witnesses.has(proof.conclusion) || !model.statementHome.has(proof.conclusion)) continue;
      if (!hasSources(candidate.submission) || !hasSources(model.statementHome.get(proof.conclusion)!.submission)) continue;
      if (proof.assumptions.every(name => witnesses.has(name))) {
        witnesses.set(proof.conclusion, candidate);
        changed = true;
      }
    }
  }
  selections.set(model, witnesses);
  return witnesses;
}

/** The index contains the manifest and direct edges. The browser
 * traverses these indexes when a reader requests a particular statement.
 * A witness may live in a different submission from its conclusion. */
export function proofIndex(model: SiteModel, submission: SiteSubmission): ProofIndex | undefined {
  if (!hasSources(submission)) return;
  const output = submission.output!;
  const index: ProofIndex = {
    lean: output.manifest.leanVersion, mathlib: output.manifest.mathlibVersion,
    modules: {}, proofs: {},
  };
  const concepts = new Map(output.concepts.map(c => [c.id, c]));
  for (const file of output.capture!.files!) {
    const match = /^(concepts|proofs)\/package\/(Lax\d+(?:Proofs)?\/.+)\.lean$/.exec(file.path);
    if (!match) continue;
    const name = match[2]!.replaceAll("/", ".");
    const concept = concepts.get(name);
    if (!concept && match[1] === "concepts") continue;
    index.modules[name] = {
      sha256: file.sha256, bytes: file.bytes,
      statements: concept?.statements.map(s => ({ id: s.id, startLine: s.startLine, endLine: s.endLine })),
    };
  }
  for (const proof of output.proofs) {
    const mod = index.modules[moduleOf(proof.path)];
    if (mod) (mod.declarations ??= []).push({ id: proof.id, assumptions: proof.assumptions });
  }
  const witnesses = groundedProofs(model);
  for (const concept of output.concepts) for (const { id } of concept.statements) {
    // Keep the same numbering as the source links beside the statement.
    const attempts = (model.statementProofs.get(id) ?? []).flatMap(({ proof, submission: owner }) => {
      if (!hasSources(owner) || proof.assumptions.every(dep => model.network.proven.has(dep))) return [];
      if (!proof.assumptions.every(dep => {
        const premise = model.statementHome.get(dep);
        return premise && hasSources(premise.submission) && (!model.network.proven.has(dep) || witnesses.has(dep));
      })) return [];
      return [{ id: proof.id, module: moduleOf(proof.path), assumptions: proof.assumptions }];
    });
    if (attempts.length) (index.attempts ??= {})[id] = attempts;
    const witness = witnesses.get(id);
    if (!witness) continue;
    const { proof } = witness;
    index.proofs[id] = {
      id: proof.id, module: moduleOf(proof.path),
      assumptions: proof.assumptions,
    };
  }
  return index;
}

const hash = (bytes: Buffer) => createHash("sha256").update(bytes).digest("hex");
const sourceCache = (cache: string, digest: string) => sourceCachePath(path.join(cache, "sources"), digest);

/** GHCR requires a registry token request that browsers cannot make across
 * origins. Mirror only source members, once per digest, never compiled code. */
export async function cacheLeanSources(model: SiteModel, cache: string, log: (message: string) => void) {
  fs.mkdirSync(path.join(cache, "sources"), { recursive: true });
  const queue = model.submissions.filter(hasSources);
  async function worker() {
    while (queue.length) {
      const submission = queue.shift()!;
      const capture = submission.output!.capture!, files = captureFiles(capture);
      const missing = new Map<string, { file: CaptureFile; location: string }>();
      for (const file of files.values()) {
        if (!/^(?:concepts|proofs)\/package\/Lax\d+(?:Proofs)?\/.+\.lean$/.test(file.path)) continue;
        const location = sourceCache(cache, file.sha256);
        if (!fs.existsSync(location) || hash(fs.readFileSync(location)) !== file.sha256)
          missing.set(file.sha256, { file, location });
      }
      if (!missing.size) continue;
      log("Fetching " + missing.size + " Lean sources for " + submission.record.id);
      for (let attempt = 0; ; attempt++) {
        try { await fetchCaptureMembers(capture, files, [...missing.values()]); break; }
        catch (error) {
          if (attempt === 2) throw error;
          await new Promise(resolve => setTimeout(resolve, 1000 * 2 ** attempt));
        }
      }
    }
  }
  await Promise.all(Array.from({ length: 4 }, worker));
}

/** Group adjacent source files in small immutable assets to avoid hundreds
 * of round trips for proofs importing many helpers. No Lean is run here. */
export function* sourceAssets(index: ProofIndex, cache: string, id: string) {
  let group: [string, Buffer][] = [], size = 0;
  function flush() {
    const content = Buffer.concat(group.map(([, bytes]) => bytes));
    const digest = hash(content);
    let offset = 0;
    for (const [name, bytes] of group) {
      const file = index.modules[name]!;
      file.bundle = digest;
      file.offset = offset;
      offset += bytes.length;
    }
    group = []; size = 0;
    return { relative: id + "/sources/" + digest + ".txt", content, shared: true };
  }
  for (const [name, file] of Object.entries(index.modules)) {
    const bytes = fs.readFileSync(sourceCache(cache, file.sha256));
    if (bytes.length !== file.bytes || hash(bytes) !== file.sha256) throw new Error("Invalid captured source for " + name);
    if (size && size + bytes.length > 512 * 1024) yield flush();
    group.push([name, bytes]); size += bytes.length;
  }
  if (group.length) yield flush();
}

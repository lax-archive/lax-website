import { createHash } from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import type { LocatedProof, SiteModel } from "./model.js";

export const PROOF_EXPORT_VERSION = 4;
const SHA256 = /^[0-9a-f]{64}$/;
const digestOf = (text: string | Buffer): string => createHash("sha256").update(text).digest("hex");
const compare = (a: string, b: string): number => a < b ? -1 : a > b ? 1 : 0;

export interface ProofExport {
  version: typeof PROOF_EXPORT_VERSION;
  input: string;
  statement: string;
  proof: string;
  digest: string;
}

const selections = new WeakMap<SiteModel, Map<string, LocatedProof>>();
const captureDigests = new WeakMap<SiteModel, Map<string, string>>();

function compiledDigest(model: SiteModel, id: string): string {
  let digests = captureDigests.get(model);
  if (!digests) { digests = new Map(); captureDigests.set(model, digests); }
  let digest = digests.get(id);
  if (!digest) {
    const files = model.submissionById.get(id)!.output!.capture!.files!;
    digest = digestOf(JSON.stringify(files
      .filter(file => /^(?:concepts|proofs)\/lib\/.+\.olean(?:\.(?:private|server))?$/.test(file.path))
      .map(file => [file.path, file.sha256]).sort(([a], [b]) => compare(a!, b!))));
    digests.set(id, digest);
  }
  return digest;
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
      if (proof.assumptions.every(name => witnesses.has(name))) {
        witnesses.set(proof.conclusion, candidate);
        changed = true;
      }
    }
  }
  selections.set(model, witnesses);
  return witnesses;
}

export interface ProofExportInput {
  home: string;
  statement: string;
  proof: string;
  version: string;
  revision: string;
  input: string;
  selected: LocatedProof[];
  submissions: string[];
  concepts: string[];
}

/** The proof forest and sealed compiled inputs determine an export. Editorial
 * changes and website styling do not invalidate existing checked proof files. */
export function proofExportInput(model: SiteModel, statement: string): ProofExportInput | undefined {
  const witnesses = groundedProofs(model), root = witnesses.get(statement);
  const home = model.statementHome.get(statement);
  if (!root || !home) return;
  const selected: LocatedProof[] = [], seen = new Set<string>();
  const visit = (name: string) => {
    if (seen.has(name)) return;
    seen.add(name);
    const witness = witnesses.get(name);
    if (!witness) throw new Error(`complete proof has an unresolved assumption: ${name}`);
    witness.proof.assumptions.forEach(visit);
    selected.push(witness);
  };
  visit(statement);
  const submissions = new Set<string>();
  const capture = (id: string) => {
    if (submissions.has(id)) return;
    const output = model.submissionById.get(id)?.output;
    if (!output?.capture?.registryBlob || !output.capture.files) throw new Error(`${id}: complete proof requires a sealed capture`);
    if (output.manifest.leanVersion !== home.output.manifest.leanVersion ||
        output.manifest.mathlibVersion !== home.output.manifest.mathlibVersion)
      throw new Error(`${id}: complete proof crosses Lean/Mathlib environments`);
    submissions.add(id);
    for (const dependency of [...output.requiredByConcepts, ...output.requiredByProofs]) {
      const dependencyId = /^Lax(\d+)(?:Proofs)?$/.exec(dependency)?.[1];
      capture(dependencyId ? `lax-${dependencyId}` : dependency);
    }
  };
  // Local previews without a capture have no proof download yet.
  if ([home.output, ...selected.map(item => item.output)].some(output => !output.capture?.registryBlob)) return;
  capture(home.output.id);
  selected.forEach(item => capture(item.output.id));
  const ids = [...submissions].sort();
  const version = home.output.manifest.leanVersion, revision = home.output.manifest.mathlibVersion;
  const input = digestOf(JSON.stringify([
    PROOF_EXPORT_VERSION, statement, version, revision,
    selected.map(({proof}) => [proof.id, proof.conclusion, [...proof.assumptions].sort()]),
    ids.map(id => [id, compiledDigest(model, id)]),
  ]));
  const concepts = [...new Set([home.concept.id, ...selected.map(item => model.statementHome.get(item.proof.conclusion)!.concept.id)])].sort();
  return { home: home.output.id, statement, proof: root.proof.id, version, revision, input, selected, submissions: ids, concepts };
}

/** Related roots can share a file. Include all potential siblings in the
 * cache key so a changed proof never leaves another file carrying stale terms. */
export function proofGroups(model: SiteModel): ProofExportInput[][] {
  const groups = new Map<string, ProofExportInput[]>();
  for (const statement of [...groundedProofs(model).keys()].sort()) {
    const input = proofExportInput(model, statement);
    if (!input) continue;
    const key = [input.home, ...input.submissions].join(" ");
    const group = groups.get(key) ?? [];
    group.push(input);
    groups.set(key, group);
  }
  for (const group of groups.values()) {
    const fingerprint = digestOf(JSON.stringify(group.map(i => i.input)));
    for (const item of group) item.input = digestOf(item.input + fingerprint);
  }
  return [...groups.values()];
}

export function proofCacheFile(cache: string, digest: string, extension: "lean" | "json" = "lean"): string {
  if (!SHA256.test(digest)) throw new Error("invalid complete-proof digest");
  return path.join(cache, "proofs", `${digest}.${extension}`);
}

export function verifiedProofFile(cache: string, digest: string): string {
  const file = proofCacheFile(cache, digest);
  if (digestOf(fs.readFileSync(file)) !== digest) throw new Error(`complete-proof digest mismatch: ${digest}`);
  return file;
}

export function readProofExport(cache: string, expected: ProofExportInput, verified = new Set<string>()): ProofExport {
  const data: ProofExport = JSON.parse(fs.readFileSync(proofCacheFile(cache, expected.input, "json"), "utf8"));
  if (data.version !== PROOF_EXPORT_VERSION || data.input !== expected.input ||
      data.statement !== expected.statement || data.proof !== expected.proof || !SHA256.test(data.digest))
    throw new Error(`invalid complete-proof cache for ${expected.statement}`);
  if (!verified.has(data.digest)) {
    verifiedProofFile(cache, data.digest);
    verified.add(data.digest);
  }
  return data;
}

export function loadProofExports(model: SiteModel, cache: string, required = false): void {
  const verified = new Set<string>();
  for (const group of proofGroups(model)) for (const input of group) {
    try { model.proofExports.set(input.statement, readProofExport(cache, input, verified)); }
    catch (error) {
      if (required) throw new Error(`complete proof for ${input.statement} is not prepared; run npm run lean:prepare`, { cause: error });
    }
  }
}

import { createHash } from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import type { LocatedProof, SiteModel } from "./model.js";

export const PROOF_EXPORT_VERSION = 3;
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
    ids.map(id => [id, model.submissionById.get(id)!.output!.capture!.files!
      .filter(file => /^(?:concepts|proofs)\/lib\/.+\.olean(?:\.(?:private|server))?$/.test(file.path))
      .map(file => [file.path, file.sha256]).sort(([a], [b]) => compare(a!, b!))]),
  ]));
  const concepts = [...new Set([home.concept.id, ...selected.map(item => model.statementHome.get(item.proof.conclusion)!.concept.id)])].sort();
  return { statement, proof: root.proof.id, version, revision, input, selected, submissions: ids, concepts };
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

export function readProofExport(cache: string, expected: ProofExportInput): ProofExport {
  const data: ProofExport = JSON.parse(fs.readFileSync(proofCacheFile(cache, expected.input, "json"), "utf8"));
  if (data.version !== PROOF_EXPORT_VERSION || data.input !== expected.input ||
      data.statement !== expected.statement || data.proof !== expected.proof || !SHA256.test(data.digest))
    throw new Error(`invalid complete-proof cache for ${expected.statement}`);
  verifiedProofFile(cache, data.digest);
  return data;
}

export function loadProofExports(model: SiteModel, cache: string, required = false): void {
  for (const statement of groundedProofs(model).keys()) {
    const input = proofExportInput(model, statement);
    if (!input) continue;
    try { model.proofExports.set(statement, readProofExport(cache, input)); }
    catch (error) {
      if (required) throw new Error(`complete proof for ${statement} is not prepared; run npm run lean:prepare`, { cause: error });
    }
  }
}

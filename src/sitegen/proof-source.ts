/** Browser-only assembly of readable Lean source. Inputs are public metadata
 * and the original files, verified against their sealed capture members. */
import type { CaptureFile, StatementEntry } from "../types.js";
import { identifierComponents, leanDeclarations, scanLeanSource, type LeanToken } from "./lean-source.js";

type Statement = Pick<StatementEntry, "id" | "startLine" | "endLine">;
type Witness = { id: string; module: string; assumptions: string[] };
type Declaration = { id: string; assumptions: string[] };
type SourceFile = Omit<CaptureFile, "path"> & { bundle?: string; offset?: number; statements?: Statement[]; declarations?: Declaration[] };
export interface ProofIndex {
  lean: string;
  mathlib: string;
  modules: Record<string, SourceFile>;
  proofs: Record<string, Witness>;
}

const archive = /^Lax(\d+)(?:Proofs)?(?:\.|$)/;
const packageNumber = (name: string): string => {
  const match = archive.exec(name);
  if (!match) throw new Error("Invalid archive name " + name);
  return match[1]!;
};

async function readSource(bundles: Map<string, Promise<ArrayBuffer>>, name: string, file: SourceFile): Promise<string> {
  const { bundle, offset, bytes } = file;
  if (!bundle || !/^[a-f0-9]{64}$/.test(bundle) || offset === undefined || !Number.isSafeInteger(offset) || offset < 0)
    throw new Error("Invalid source location for " + name);
  if (!bundles.has(bundle)) bundles.set(bundle, (async () => {
    const url = new URL("../lax-" + packageNumber(name) + "/sources/" + bundle + ".txt", import.meta.url);
    const response = await fetch(url, { signal: AbortSignal.timeout(45000) });
    if (!response.ok) throw new Error("Could not retrieve the captured source for " + name);
    return await response.arrayBuffer();
  })());
  const data = (await bundles.get(bundle)!).slice(offset, offset + bytes);
  const hash = await crypto.subtle.digest("SHA-256", data);
  const digest = Array.from(new Uint8Array(hash), byte => byte.toString(16).padStart(2, "0")).join("");
  if (data.byteLength !== file.bytes || digest !== file.sha256)
    throw new Error(name + " differs from the validated capture. Assembly stopped.");
  return new TextDecoder("utf-8", { fatal: true }).decode(data).replaceAll("\r\n", "\n");
}

interface Module {
  name: string;
  imports: string[];
  source: string;
  statements?: Statement[];
  declarations?: Declaration[];
}

/** Read only the header. A word such as "import" inside a doc comment,
 * quoted syntax or a string must never cause an extra network request. */
function parseModule(name: string, source: string, statements?: Statement[]): Module {
  const imports: string[] = [], { tokens } = scanLeanSource(source);
  let i = 0, body = "", last = 0;
  if (tokens[i]?.text === "module") last = tokens[i++]!.end;
  while (i < tokens.length) {
    const start = tokens[i]!.start;
    while (["public", "private", "meta"].includes(tokens[i]?.text ?? "")) i++;
    if (tokens[i]?.text !== "import") break;
    i++;
    if (tokens[i]?.text === "all") i++;
    const dep = tokens[i++];
    if (!dep?.name) throw new Error("Unrecognized import in " + name);
    imports.push(dep.name.join("."));
    body += source.slice(last, start) + source.slice(start, dep.end).replace(/[^\n]/g, "");
    last = dep.end;
  }
  // Keep the original line numbers for the archive's statement ranges.
  return { name, imports, statements, source: body + source.slice(last) };
}

export async function assembleProof(statement: string, progress: (count: number) => void): Promise<string> {
  const bundles = new Map<string, Promise<ArrayBuffer>>();
  const indexes = new Map<string, Promise<ProofIndex>>();
  function indexFor(name: string): Promise<ProofIndex> {
    const number = packageNumber(name);
    if (!indexes.has(number)) indexes.set(number, (async () => {
      const response = await fetch(new URL("../lax-" + number + "/proofs.json", import.meta.url));
      if (!response.ok) throw new Error("Missing proof index for Lax" + number + ".");
      return await response.json() as ProofIndex;
    })());
    return indexes.get(number)!;
  }
  const home = await indexFor(statement);
  const check = (index: ProofIndex) => {
    if (home.lean !== index.lean || home.mathlib !== index.mathlib)
      throw new Error("The proof spans different Lean or Mathlib versions.");
  };
  const selected = new Map<string, Witness>(), visiting = new Set<string>();
  async function visit(id: string): Promise<void> {
    if (selected.has(id)) return;
    if (visiting.has(id)) throw new Error("Circular dependency at " + id);
    visiting.add(id);
    const index = await indexFor(id);
    check(index);
    const proof = index.proofs[id];
    if (!proof) throw new Error("No complete proof is available for " + id);
    for (const dep of proof.assumptions) await visit(dep);
    visiting.delete(id);
    selected.set(id, proof);
  }
  await visit(statement);

  // Discover helper imports from the files themselves. Deduplicate at
  // enqueue time, and use bounded concurrency even for very large proofs.
  const queue: string[] = [], requested = new Set<string>(), modules = new Map<string, Module>();
  let bytes = 0;
  function enqueue(name: string) {
    if (!archive.test(name) || requested.has(name)) return;
    requested.add(name);
    queue.push(name);
  }
  for (const proof of selected.values()) enqueue(proof.module);
  async function load(name: string) {
    const index = await indexFor(name);
    check(index);
    let item: Module;
    if (!name.includes(".")) {
      // Lake's generated package root imports every module of that package.
      item = { name, source: "", imports: Object.keys(index.modules).filter(id => id.startsWith(name + ".")) };
    } else {
      const file = index.modules[name];
      if (!file) throw new Error("Missing captured Lean module " + name);
      bytes += file.bytes;
      if (bytes > 64 * 1024 * 1024) throw new Error("This proof exceeds the browser assembly limit of 64 MiB.");
      item = parseModule(name, await readSource(bundles, name, file), file.statements);
      item.declarations = file.declarations;
    }
    modules.set(name, item);
    item.imports.forEach(enqueue);
    progress(modules.size);
  }
  while (queue.length) await Promise.all(queue.splice(0, 8).map(load));

  // Network completion order must have no influence on the resulting file.
  const ordered: Module[] = [], seen = new Set<string>(), imports = new Set(["Batteries.Tactic.Alias"]);
  function order(name: string) {
    if (seen.has(name)) return;
    seen.add(name);
    const mod = modules.get(name);
    if (!mod) { imports.add(name); return; }
    mod.imports.forEach(order);
    if (mod.source) ordered.push(mod);
  }
  for (const proof of selected.values()) order(proof.module);
  const header = ["-- Lax complete proof of " + statement, "-- Lean: " + home.lean, "-- Mathlib: " + home.mathlib,
    "-- Lax checked the original modules separately. Check the combined file in Lean.", "",
    ...Array.from(imports, name => "import " + name)];
  const sections = renderModules(ordered, selected);
  return [header.join("\n"), ...sections, "#print axioms " + statement + "\n"].join("\n\n");
}

/** Some authors use 'type_of% @statement' for a theorem's type. Preserve
 * the proposition, without introducing a constant asserting that it holds. */
function proposition(source: string, id: string): string {
  const { tokens } = scanLeanSource(source);
  const start = tokens.findIndex(t => t.text === "axiom");
  let depth = 0;
  for (let i = start + 2; start >= 0 && i < tokens.length; i++) {
    const token = tokens[i]!;
    if ("({[⦃".includes(token.text)) depth++;
    if (")}]⦄".includes(token.text)) depth--;
    if (!depth && token.text === ":") {
      const args = source.slice(tokens[start + 1]!.end, token.start).trim();
      return "def " + tokens[start + 1]!.text + "_statement : Prop := " +
        (args ? "∀ " + args + ", " : "") + source.slice(token.end).trim();
    }
  }
  throw new Error("Could not recover the proposition of " + id);
}

function removeAxioms(mod: Module, types: Set<string>): string {
  if (!mod.statements?.length) return mod.source;
  const lines = mod.source.split("\n");
  for (const { id, startLine, endLine } of mod.statements) {
    if (!startLine || !endLine || endLine > lines.length) throw new Error("Missing source range for " + id);
    const original = lines.slice(startLine - 1, endLine).join("\n");
    if (!scanLeanSource(original).tokens.some(t => t.text === "axiom"))
      throw new Error("Cannot locate the statement of " + id);
    lines.fill("", startLine - 1, endLine);
    if (types.has(id)) lines[startLine - 1] = proposition(original, id);
  }
  return lines.join("\n");
}

// Lean private names are file-local. Only disambiguate a private name if
// the combined source actually has a collision in the same namespace.
function separatePrivateNames(modules: Module[]) {
  const owners = new Map<string, { mod: Module; private: boolean }>();
  const conflicts = new Map<Module, Set<string>>();
  for (const mod of modules) {
    for (const decl of leanDeclarations(scanLeanSource(mod.source))) {
      const full = decl.name.join("."), previous = owners.get(full);
      const current = { mod, private: decl.private };
      if (previous && previous.mod !== mod) {
        for (const item of [previous, current]) if (item.private) {
          if (!conflicts.has(item.mod)) conflicts.set(item.mod, new Set());
          conflicts.get(item.mod)!.add(decl.name.at(-1)!);
        }
      }
      owners.set(full, current);
    }
  }
  for (const [mod, names] of conflicts) {
    const suffix = "_lax" + (modules.indexOf(mod) + 1);
    const { tokens } = scanLeanSource(mod.source);
    let source = "", last = 0;
    for (const token of tokens) {
      if (!token.name?.some(part => names.has(part))) continue;
      const parts = identifierComponents(token);
      token.name.forEach((part, i) => {
        if (!names.has(part)) return;
        const range = parts[i]!;
        source += mod.source.slice(last, range.start) + "«" + part + suffix + "»";
        last = range.end;
      });
    }
    mod.source = source + mod.source.slice(last);
  }
}

function scopes(lines: string[], tokens: LeanToken[], before: number) {
  const stack: string[][] = [[]], ends = ["end"];
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i]!;
    if (t.line >= before) break;
    if (tokens[i - 1]?.line === t.line) continue;
    const line = lines[t.line - 1]!.trim();
    if (t.text === "mutual") { stack.push([]); ends.push("end"); }
    else if (/^(?:noncomputable |public |meta )*(?:namespace|section)\b/.test(line)) {
      stack.push([line]);
      const label = line.match(/(?:namespace|section)\s+([^\s]+)/)?.[1];
      ends.push(label && !label.startsWith("--") && !label.startsWith("/-") ? "end " + label : "end");
    } else if (t.text === "end" && stack.length > 1) { stack.pop(); ends.pop(); }
    else if (/^(?:open|variable|universe|set_option|include|omit)\b/.test(line)) {
      let last = t.line;
      while (last < lines.length && /^\s+\S/.test(lines[last]!)) last++;
      const command = lines.slice(t.line - 1, last).join("\n");
      if (!/\bin\s*$/.test(command)) stack.at(-1)!.push(command);
    }
  }
  return { prefix: stack.flat().join("\n"), end: "\n" + ends.reverse().join("\n") };
}

interface Part { name: string; source: string; statement?: string }

/** Several proof declarations can share a module. A helper imported by that
 * module can itself use one of its conclusions. Keep these proofs separate
 * so they can appear before the first use of their statement. */
function splitModule(mod: Module, conclusions: Map<string, string>, selected: Map<string, Witness>): Part[] {
  const lex = scanLeanSource(mod.source), lines = mod.source.split("\n");
  const { tokens } = lex;
  if (tokens.some(t => ["axiom", "axioms", "sorry", "admit"].includes(t.text)))
    throw new Error("The combined source still contains an assumption or incomplete proof in " + mod.name);
  const wrap = (body: string, end: string) => "-- " + mod.name + "\nsection\n" + body.trim() + end;
  const end = scopes(lines, tokens, Infinity).end;
  // Other registered theorems may be called directly by their proof name,
  // so they are also helpers. Keep them unless they rely on a statement
  // outside this proof. Their direct dependencies are already in the index.
  const ids = (mod.declarations ?? []).filter(d =>
    conclusions.has(d.id) || d.assumptions.some(id => !selected.has(id))).map(d => d.id);
  if (!ids.length || (ids.length === 1 && conclusions.has(ids[0]!)))
    return [{ name: mod.name, source: wrap(mod.source, end), statement: conclusions.get(ids[0]!) }];

  const decls = leanDeclarations(lex), parts: Part[] = [], body = [...lines];
  for (const id of ids) {
    const decl = decls.find(d => d.name.join(".") === id);
    const short = id.split(".").at(-1);
    const token = decl?.token ?? tokens.find((t, i) => t.name?.at(-1) === short &&
      ["theorem", "lemma"].includes(tokens[i - 1]?.text ?? ""));
    if (!token) throw new Error("Cannot locate the original theorem " + id);
    const start = decl?.startLine ?? tokens[tokens.indexOf(token) - 1]!.leadingCommentLine ?? token.line;
    const indent = lines[token.line - 1]!.search(/\S/);
    const next = tokens.find(t => t.line > token.line && t.column <= indent);
    const stop = (next?.leadingCommentLine ?? next?.line ?? lines.length + 1) - 1;
    const statement = conclusions.get(id);
    if (statement) {
      const scope = scopes(lines, tokens, start);
      const source = wrap(scope.prefix + "\n\n" + lines.slice(start - 1, stop).join("\n"), scope.end);
      parts.push({ name: mod.name, source, statement });
    }
    body.fill("", start - 1, stop);
  }
  const helpers = body.join("\n").replace(/\n{3,}/g, "\n\n");
  if (leanDeclarations(scanLeanSource(helpers)).length)
    parts.unshift({ name: mod.name, source: wrap(helpers, end) });
  return parts;
}

function renderModules(modules: Module[], selected: Map<string, Witness>): string[] {
  const conclusions = new Map(Array.from(selected, ([id, witness]) => [witness.id, id]));
  const types = new Set<string>();
  for (const mod of modules) if (mod.source.includes("type_of")) {
    const { tokens } = scanLeanSource(mod.source);
    for (let i = tokens.length - 4; i >= 0; i--) {
      const t = tokens[i]!, name = tokens[i + 3]!;
      if (t.text !== "type_of" || tokens[i + 1]!.text !== "%" || tokens[i + 2]!.text !== "@" ||
          !archive.test(name.text) || name.text.split(".")[0]!.endsWith("Proofs")) continue;
      types.add(name.text);
      mod.source = mod.source.slice(0, t.start) + name.text + "_statement" + mod.source.slice(name.end);
    }
  }
  for (const mod of modules) mod.source = removeAxioms(mod, types);
  separatePrivateNames(modules);
  const concepts = modules.filter(m => m.statements), proofs = modules.filter(m => !m.statements);
  const parts = [...concepts, ...proofs].flatMap(mod => splitModule(mod, conclusions, selected));
  const byStatement = new Map<string, Part>();
  for (const part of parts) if (part.statement) byStatement.set(part.statement, part);
  const result: string[] = [], done = new Set<Part>(), active = new Set<Part>();
  function emit(part: Part) {
    if (done.has(part)) return;
    if (active.has(part)) throw new Error("Cannot order the supporting proofs in " + part.name);
    active.add(part);
    const witness = part.statement && selected.get(part.statement);
    if (witness) for (const dep of witness.assumptions) emit(byStatement.get(dep)!);
    for (const token of scanLeanSource(part.source).tokens) {
      const dependency = byStatement.get(token.text);
      if (dependency && dependency !== part) emit(dependency);
    }
    result.push(part.source);
    if (witness) result.push("alias " + part.statement + " := " + witness.id);
    active.delete(part);
    done.add(part);
  }
  for (const id of selected.keys()) if (!byStatement.has(id)) throw new Error("Missing proof of " + id);
  parts.forEach(emit);
  return result;
}

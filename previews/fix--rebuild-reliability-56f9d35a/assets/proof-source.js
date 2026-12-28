import { identifierComponents, leanDeclarations, scanLeanSource } from "./lean-source.js";
const archive = /^Lax(\d+)(?:Proofs)?(?:\.|$)/;
const packageNumber = (name) => {
    const match = archive.exec(name);
    if (!match)
        throw new Error("Invalid archive name " + name);
    return match[1];
};
async function readSource(bundles, name, file) {
    const { bundle, offset, bytes } = file;
    if (!bundle || !/^[a-f0-9]{64}$/.test(bundle) || offset === undefined || !Number.isSafeInteger(offset) || offset < 0)
        throw new Error("Invalid source location for " + name);
    if (!bundles.has(bundle))
        bundles.set(bundle, (async () => {
            const url = new URL("../lax-" + packageNumber(name) + "/sources/" + bundle + ".txt", import.meta.url);
            const response = await fetch(url, { signal: AbortSignal.timeout(45000) });
            if (!response.ok)
                throw new Error("Could not retrieve the captured source for " + name);
            return await response.arrayBuffer();
        })());
    const data = (await bundles.get(bundle)).slice(offset, offset + bytes);
    const hash = await crypto.subtle.digest("SHA-256", data);
    const digest = Array.from(new Uint8Array(hash), byte => byte.toString(16).padStart(2, "0")).join("");
    if (data.byteLength !== file.bytes || digest !== file.sha256)
        throw new Error(name + " differs from the validated capture. Assembly stopped.");
    return new TextDecoder("utf-8", { fatal: true }).decode(data).replaceAll("\r\n", "\n");
}
/** Read only the header. A word such as "import" inside a doc comment,
 * quoted syntax or a string must never cause an extra network request. */
function parseModule(name, source, statements) {
    const imports = [], { tokens } = scanLeanSource(source);
    let i = 0, body = "", last = 0;
    if (tokens[i]?.text === "module")
        last = tokens[i++].end;
    while (i < tokens.length) {
        const start = tokens[i].start;
        while (["public", "private", "meta"].includes(tokens[i]?.text ?? ""))
            i++;
        if (tokens[i]?.text !== "import")
            break;
        i++;
        if (tokens[i]?.text === "all")
            i++;
        const dep = tokens[i++];
        if (!dep?.name)
            throw new Error("Unrecognized import in " + name);
        imports.push(dep.name.join("."));
        body += source.slice(last, start) + source.slice(start, dep.end).replace(/[^\n]/g, "");
        last = dep.end;
    }
    // Keep the original line numbers for the archive's statement ranges.
    return { name, imports, statements, source: body + source.slice(last) };
}
export async function assembleProof(statement, progress, attempt) {
    const bundles = new Map();
    const indexes = new Map();
    function indexFor(name) {
        const number = packageNumber(name);
        if (!indexes.has(number))
            indexes.set(number, (async () => {
                const response = await fetch(new URL("../lax-" + number + "/proofs.json", import.meta.url));
                if (!response.ok)
                    throw new Error("Missing proof index for Lax" + number + ".");
                return await response.json();
            })());
        return indexes.get(number);
    }
    const home = await indexFor(statement);
    const check = (index) => {
        if (home.lean !== index.lean || home.mathlib !== index.mathlib)
            throw new Error("The proof spans different Lean or Mathlib versions.");
    };
    const selected = new Map(), visiting = new Set();
    const open = new Set();
    async function visit(id) {
        if (selected.has(id) || open.has(id))
            return;
        if (visiting.has(id))
            throw new Error("Circular dependency at " + id);
        visiting.add(id);
        const index = await indexFor(id);
        check(index);
        const root = attempt !== undefined && id === statement;
        const proof = root ? index.attempts?.[id]?.find(p => p.id === attempt) :
            index.proofs[id] ?? (attempt ? index.attempts?.[id]?.find(p => p.assumptions.every(dep => !visiting.has(dep))) : undefined);
        if (!proof) {
            if (root)
                throw new Error("No such proof attempt for " + id);
            if (!attempt)
                throw new Error("No complete proof is available for " + id);
            // An open leaf or the premise that would close a cycle stays an axiom.
            open.add(id);
            visiting.delete(id);
            return;
        }
        for (const dep of proof.assumptions) {
            if (root && dep === id)
                open.add(id);
            else
                await visit(dep);
        }
        visiting.delete(id);
        selected.set(id, proof);
    }
    await visit(statement);
    // Discover helper imports from the files themselves. Deduplicate at
    // enqueue time, and use bounded concurrency even for very large proofs.
    const queue = [], requested = new Set(), modules = new Map();
    const references = new Set();
    let bytes = 0;
    function enqueue(name) {
        if (!archive.test(name) || requested.has(name))
            return;
        requested.add(name);
        queue.push(name);
    }
    for (const proof of selected.values())
        enqueue(proof.module);
    async function load(name) {
        const index = await indexFor(name);
        check(index);
        let item;
        if (!name.includes(".")) {
            // Lake's generated package root imports every module of that package.
            item = { name, source: "", imports: Object.keys(index.modules).filter(id => id.startsWith(name + ".")) };
        }
        else {
            const file = index.modules[name];
            if (!file)
                throw new Error("Missing captured Lean module " + name);
            bytes += file.bytes;
            if (bytes > 64 * 1024 * 1024)
                throw new Error("This proof exceeds the browser assembly limit of 64 MiB.");
            item = parseModule(name, await readSource(bundles, name, file), file.statements);
            item.declarations = file.declarations;
        }
        return item;
    }
    // Imports may contain helpers for other theorems as well. If a helper
    // refers to a registered statement by name, its proof is needed to check
    // the whole file even when the selected theorem never calls that helper.
    do {
        while (queue.length) {
            const batch = await Promise.all(queue.splice(0, 8).map(load));
            for (const mod of batch) {
                modules.set(mod.name, mod);
                mod.imports.forEach(enqueue);
                if (!mod.statements) {
                    const lex = scanLeanSource(mod.source), { tokens } = lex;
                    // A helper may use e.g. GrundyProperties.losing_iff_zero under
                    // "open Lax783278". Resolve only names in that archive's index.
                    const opened = new Set();
                    if (mod.source.includes("open"))
                        leanDeclarations(lex, undefined, ({ kind, token }) => {
                            if (kind === "open" && /^Lax\d+$/.test(token.text))
                                opened.add(token.text);
                        });
                    const shortNames = new Map();
                    for (const name of opened)
                        if (indexes.has(packageNumber(name))) {
                            const index = await indexFor(name);
                            for (const id of Object.keys(index.proofs)) {
                                const short = id.slice(name.length + 1);
                                // Ambiguous short names require Lean's name resolution.
                                shortNames.set(short, shortNames.has(short) ? "" : id);
                            }
                        }
                    for (const [i, token] of tokens.entries()) {
                        if (!token.name || token.name.length < 2)
                            continue;
                        if (tokens[i - 3]?.text === "type_of" && tokens[i - 2]?.text === "%" && tokens[i - 1]?.text === "@")
                            continue;
                        const ref = /^Lax\d+\./.test(token.text) ? token.text : shortNames.get(token.text);
                        if (!ref)
                            continue;
                        references.add(ref);
                        (mod.references ??= new Set()).add(ref);
                    }
                }
            }
            progress(modules.size);
        }
        for (const ref of references) {
            if (selected.has(ref) || !indexes.has(packageNumber(ref)))
                continue;
            const index = await indexFor(ref);
            if (Object.hasOwn(index.proofs, ref))
                await visit(ref);
        }
        for (const proof of selected.values())
            enqueue(proof.module);
    } while (queue.length);
    // A concept import supplies the statement but not the proof module.
    // Order the latter and its helpers first whenever the imports allow it.
    // A wrapper that imports its own caller must be inserted later, below.
    function dependsOn(name, target, visited = new Set()) {
        if (name === target)
            return true;
        if (visited.has(name))
            return false;
        visited.add(name);
        return modules.get(name)?.imports.some(dep => dependsOn(dep, target, visited)) ?? false;
    }
    for (const mod of modules.values()) {
        if (mod.statements)
            continue;
        for (const ref of mod.references ?? []) {
            const dep = selected.get(ref)?.module;
            if (dep && !mod.imports.includes(dep) && !dependsOn(dep, mod.name))
                mod.imports.push(dep);
        }
    }
    // Network completion order must have no influence on the resulting file.
    const ordered = [], seen = new Set(), imports = new Set(["Batteries.Tactic.Alias"]);
    function order(name) {
        if (seen.has(name))
            return;
        seen.add(name);
        const mod = modules.get(name);
        if (!mod) {
            imports.add(name);
            return;
        }
        mod.imports.forEach(order);
        if (mod.source)
            ordered.push(mod);
    }
    for (const proof of selected.values())
        order(proof.module);
    const header = [attempt ? "-- Lax proof attempt for " + statement : "-- Lax complete proof of " + statement,
        ...(attempt ? ["-- Attempt: " + attempt, ...Array.from(open, id => "-- Open assumption: " + id)] : []),
        "-- Lean: " + home.lean, "-- Mathlib: " + home.mathlib,
        "-- Lax checked the original modules separately. Check the combined file in Lean.", "",
        ...Array.from(imports, name => "import " + name)];
    const sections = renderModules(ordered, selected, open);
    return [header.join("\n"), ...sections, "#print axioms " + (attempt ?? statement) + "\n"].join("\n\n");
}
/** Some authors use 'type_of% @statement' for a theorem's type. Preserve
 * the proposition, without introducing a constant asserting that it holds. */
function proposition(source, id) {
    const { tokens } = scanLeanSource(source);
    const start = tokens.findIndex(t => t.text === "axiom");
    let depth = 0;
    for (let i = start + 2; start >= 0 && i < tokens.length; i++) {
        const token = tokens[i];
        if ("({[⦃".includes(token.text))
            depth++;
        if (")}]⦄".includes(token.text))
            depth--;
        if (!depth && token.text === ":") {
            const args = source.slice(tokens[start + 1].end, token.start).trim();
            return "def " + tokens[start + 1].text + "_statement : Prop := " +
                (args ? "∀ " + args + ", " : "") + source.slice(token.end).trim();
        }
    }
    throw new Error("Could not recover the proposition of " + id);
}
function removeAxioms(mod, types, open) {
    if (!mod.statements?.length)
        return mod.source;
    const lines = mod.source.split("\n");
    const removed = new Set();
    for (const { id, startLine, endLine } of mod.statements) {
        if (!startLine || !endLine || endLine > lines.length)
            throw new Error("Missing source range for " + id);
        const original = lines.slice(startLine - 1, endLine).join("\n");
        if (!scanLeanSource(original).tokens.some(t => t.text === "axiom"))
            throw new Error("Cannot locate the statement of " + id);
        if (open.has(id))
            continue;
        let start = startLine - 1;
        // 'open Classical in' and similar commands apply just to this axiom.
        // Leaving one behind would apply it to the next command, even an end.
        if (!types.has(id)) {
            while (start > 0 && /^\s*(?:open|set_option|omit|include)\b.*\bin\s*$/.test(lines[start - 1]))
                start--;
        }
        for (let i = start; i < endLine; i++)
            removed.add(i);
        if (types.has(id)) {
            lines[start] = proposition(original, id);
            removed.delete(start);
        }
    }
    return lines.filter((_, i) => !removed.has(i)).join("\n");
}
// Lean private names are file-local. Independent imports can also contain
// public helpers with identical names. Disambiguate only actual collisions.
function separateNames(modules) {
    const owners = new Map();
    const conflicts = new Map();
    for (const mod of modules) {
        for (const decl of leanDeclarations(scanLeanSource(mod.source))) {
            const full = decl.name.join("."), previous = owners.get(full);
            const current = { mod, private: decl.private };
            if (previous && previous.mod !== mod) {
                for (const item of [previous, current])
                    if (item.private || (!previous.private && item === current)) {
                        if (!conflicts.has(item.mod))
                            conflicts.set(item.mod, new Set());
                        conflicts.get(item.mod).add(decl.name.at(-1));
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
            if (!token.name?.some(part => names.has(part)))
                continue;
            const parts = identifierComponents(token);
            token.name.forEach((part, i) => {
                if (!names.has(part))
                    return;
                const range = parts[i];
                source += mod.source.slice(last, range.start) + "«" + part + suffix + "»";
                last = range.end;
            });
        }
        mod.source = source + mod.source.slice(last);
    }
}
function scopes(lines, tokens, before) {
    const stack = [[]], ends = ["end"];
    for (let i = 0; i < tokens.length; i++) {
        const t = tokens[i];
        if (t.line >= before)
            break;
        if (tokens[i - 1]?.line === t.line)
            continue;
        const line = lines[t.line - 1].trim();
        if (t.text === "mutual") {
            stack.push([]);
            ends.push("end");
        }
        else if (/^(?:noncomputable |public |meta )*(?:namespace|section)\b/.test(line)) {
            stack.push([line]);
            const label = line.match(/(?:namespace|section)\s+([^\s]+)/)?.[1];
            ends.push(label && !label.startsWith("--") && !label.startsWith("/-") ? "end " + label : "end");
        }
        else if (t.text === "end" && stack.length > 1) {
            stack.pop();
            ends.pop();
        }
        else if (/^(?:open|variable|universe|set_option|include|omit)\b/.test(line)) {
            let last = t.line;
            while (last < lines.length && /^\s+\S/.test(lines[last]))
                last++;
            const command = lines.slice(t.line - 1, last).join("\n");
            if (!/\bin\s*$/.test(command))
                stack.at(-1).push(command);
        }
    }
    return { prefix: stack.flat().join("\n"), end: "\n" + ends.reverse().join("\n") };
}
function proofRange(lines, tokens, decls, id) {
    const decl = decls.find(d => d.name.join(".") === id);
    const short = id.split(".").at(-1);
    const token = decl?.token ?? tokens.find((t, i) => t.name?.at(-1) === short &&
        ["theorem", "lemma"].includes(tokens[i - 1]?.text ?? ""));
    if (!token)
        throw new Error("Cannot locate the original theorem " + id);
    let start = (decl?.startLine ?? tokens[tokens.indexOf(token) - 1].leadingCommentLine ?? token.line) - 1;
    while (start > 0 && /\bin\s*$/.test(lines[start - 1]))
        start--;
    const indent = lines[token.line - 1].search(/\S/);
    // A long type can continue at column zero, e.g. with a quantifier.
    const next = tokens.find(t => t.line > token.line && t.column <= indent &&
        !["∀", "∃", "→", "↔", "∧", "∨", "=", "|"].includes(t.text));
    const stop = (next?.leadingCommentLine ?? next?.line ?? lines.length + 1) - 1;
    return { start, stop };
}
/** Keep helpers and proofs in their original order, installing aliases
 * immediately after each witness. Only move a proof out of its module when
 * an earlier helper needs it, replaying its namespace and variable scopes. */
function splitModule(mod, conclusions, selected, earlierUses, earlierModules, open) {
    const lex = scanLeanSource(mod.source), lines = mod.source.split("\n");
    const { tokens } = lex;
    const allowed = mod.statements?.filter(s => open.has(s.id)).length ?? 0;
    if (tokens.filter(t => t.text === "axiom").length !== allowed ||
        tokens.some((t, i) => ["sorry", "admit"].includes(t.text) ||
            (t.text === "axioms" && !(tokens[i - 2]?.text === "#" && tokens[i - 1]?.text === "print"))))
        throw new Error("The combined source still contains an assumption or incomplete proof in " + mod.name);
    const wrap = (body, end) => "-- " + mod.name + "\nsection\n" + body.trim() + end;
    const end = scopes(lines, tokens, Infinity).end;
    const decls = mod.declarations?.length || mod.references?.size ? leanDeclarations(lex) : [];
    const parts = [], body = [...lines], aliases = new Map();
    const firstUse = new Map();
    for (const t of tokens)
        if (selected.has(t.text) && !firstUse.has(t.text))
            firstUse.set(t.text, t.line);
    for (const { id, assumptions } of mod.declarations ?? []) {
        const statement = conclusions.get(id);
        // Other registered theorems can be called directly by proof name.
        if (!statement && assumptions.every(dep => selected.has(dep)))
            continue;
        // A proof assuming its own conclusion must keep the original axiom and
        // its own theorem name. Aliasing it would redeclare the open statement.
        if (statement && open.has(statement))
            continue;
        const { start, stop } = proofRange(lines, tokens, decls, id);
        // If A refers to a later B, keep A independent as well. Otherwise a
        // later C needed by B can get grouped with A, creating a spurious cycle.
        const forward = assumptions.some(dep => {
            const witness = selected.get(dep);
            return witness?.module === mod.name && decls.some(d => d.token.line > stop && d.name.join(".") === witness.id);
        });
        if (statement && !forward && !earlierUses.has(statement) && (firstUse.get(statement) ?? Infinity) > start) {
            body[stop - 1] += "\n\nalias _root_." + statement + " := _root_." + id;
            aliases.set(stop - 1, statement);
            continue;
        }
        if (statement) {
            const scope = scopes(lines, tokens, start + 1);
            const text = wrap(scope.prefix + "\n\n" + lines.slice(start, stop).join("\n"), scope.end);
            parts.push({ name: mod.name, source: text + "\n\nalias " + statement + " := " + id, provides: [statement] });
        }
        body.fill("", start, stop);
    }
    // A wrapper may call a helper defined in this very module. Keep the
    // helper before that wrapper, then resume at the first use of its alias.
    const cuts = new Set();
    for (const token of tokens) {
        const proof = selected.get(token.text);
        if (!proof || earlierUses.has(token.text) || !body[token.line - 1])
            continue;
        earlierUses.add(token.text);
        if (earlierModules.has(proof.module) ||
            (proof.module === mod.name && [...aliases.values()].includes(token.text)))
            continue;
        const decl = [...decls].reverse().find(d => d.token.line <= token.line);
        if (!decl || decl === decls[0])
            continue;
        let cut = decl.startLine - 1;
        while (cut > 0 && /\bin\s*$/.test(lines[cut - 1]))
            cut--;
        cuts.add(cut);
    }
    earlierModules.add(mod.name);
    const helpers = [];
    let start = 0, prefix = "";
    for (const stop of [...cuts, lines.length]) {
        const scope = stop === lines.length ? { end, prefix: "" } : scopes(lines, tokens, stop + 1);
        const text = body.slice(start, stop).filter((line, i) => line || !lines[start + i]).join("\n");
        const provides = [...aliases].filter(([line]) => line >= start && line < stop).map(([, id]) => id);
        if (provides.length || !mod.declarations?.length || leanDeclarations(scanLeanSource(text)).length)
            helpers.push({ name: mod.name, source: wrap(prefix + text, scope.end), provides });
        prefix = scope.prefix + "\n\n";
        start = stop;
    }
    return [...helpers, ...parts];
}
function renderModules(modules, witnesses, open) {
    const conclusions = new Map(Array.from(witnesses, ([id, witness]) => [witness.id, id]));
    const selected = new Map(witnesses);
    for (const id of open)
        selected.delete(id);
    const types = new Set();
    for (const mod of modules)
        if (mod.source.includes("type_of")) {
            const { tokens } = scanLeanSource(mod.source);
            for (let i = tokens.length - 4; i >= 0; i--) {
                const t = tokens[i], name = tokens[i + 3];
                if (t.text !== "type_of" || tokens[i + 1].text !== "%" || tokens[i + 2].text !== "@" ||
                    !archive.test(name.text) || name.text.split(".")[0].endsWith("Proofs"))
                    continue;
                if (open.has(name.text))
                    continue;
                types.add(name.text);
                mod.source = mod.source.slice(0, t.start) + name.text + "_statement" + mod.source.slice(name.end);
            }
        }
    for (const mod of modules)
        mod.source = removeAxioms(mod, types, open);
    separateNames(modules);
    const concepts = modules.filter(m => m.statements), proofs = modules.filter(m => !m.statements);
    // Additional Mathlib imports introduce the deprecated Tree.node alias,
    // shadowing the constructor from the opened Geography namespace.
    for (const mod of proofs)
        if (mod.name === "Lax366914Proofs.Restriction") {
            mod.source = mod.source.replace("congrArg (Tree.node M)", "congrArg (Lax366914.Geography.Tree.node M)");
        }
    // A bridge_concepts command can enumerate the file names of imports
    // to install aliases. In one file, those constants are local. Adapt
    // only the known loop, retaining the author's aliasing and filtering.
    const imported = [
        "  for i in [:env.header.moduleNames.size] do",
        "    let m := env.header.moduleNames[i]!",
        "    unless s.isPrefixOf m && m != s do continue",
        "    for n in env.header.moduleData[i]!.constNames do",
    ].join("\n");
    for (const mod of proofs)
        if (mod.source.includes('elab "bridge_concepts "') && mod.source.includes(imported)) {
            const names = concepts.map(c => "`" + c.name);
            mod.source = mod.source.replace(imported, [
                "  -- The captured concepts are defined earlier in this combined file.",
                "  for m in [" + names.join(", ") + "] do",
                "    unless s.isPrefixOf m && m != s do continue",
                "    for (n, _) in env.constants.map₂.toList do",
            ].join("\n"));
        }
    // This deeply nested reduction needs more heartbeats when the interpreter
    // definitions are local. Keep the change confined to the one theorem.
    for (const mod of proofs)
        if (mod.name === "Lax759944Proofs.RamToTM.FiniteSimulation") {
            mod.source = mod.source.replace("set_option maxHeartbeats 5000000 in\ntheorem finite_div_to_fetch ", "-- Allow extra reduction in this combined file.\nset_option maxHeartbeats 12000000 in\ntheorem finite_div_to_fetch ");
        }
    const earlierUses = new Set(), earlierModules = new Set();
    const parts = [...concepts, ...proofs].flatMap(mod => splitModule(mod, conclusions, selected, earlierUses, earlierModules, open));
    const byStatement = new Map();
    for (const part of parts)
        for (const statement of part.provides)
            byStatement.set(statement, part);
    const result = [], done = new Set(), active = new Set();
    function emit(part) {
        if (done.has(part))
            return;
        if (active.has(part))
            throw new Error("Cannot order the supporting proofs in " + part.name);
        active.add(part);
        for (const id of part.provides)
            for (const dep of selected.get(id).assumptions) {
                if (open.has(dep))
                    continue;
                const dependency = byStatement.get(dep);
                if (dependency !== part)
                    emit(dependency);
            }
        for (const token of scanLeanSource(part.source).tokens) {
            const dependency = byStatement.get(token.text);
            if (dependency && dependency !== part)
                emit(dependency);
        }
        result.push(part.source);
        active.delete(part);
        done.add(part);
    }
    for (const id of selected.keys())
        if (!byStatement.has(id))
            throw new Error("Missing proof of " + id);
    parts.forEach(emit);
    return result;
}
//# sourceMappingURL=proof-source.js.map
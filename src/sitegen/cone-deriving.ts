import type { ConeModule } from "./dependency-cones.js";
import { nameKey, nameParts, scanLeanSource, type LeanToken } from "./lean-source.js";

export interface ConeDeriver { className: string; handler: string }

const registrations = new WeakMap<ConeModule, ConeDeriver[]>();

/** Recognize the standard, direct registration form. Leave arbitrary
 * initialization code alone; it cannot safely be replayed during elaboration. */
export function coneDerivers(data: ConeModule, source: string): ConeDeriver[] {
  const cached = registrations.get(data);
  if (cached) return cached;
  const result: ConeDeriver[] = [];
  for (const command of data.commands) {
    if (command.kind !== "Lean.Parser.Command.initialize" ||
        !command.uses.includes("Lean.Elab.registerDerivingHandler")) continue;
    const match = /^initialize\s+(?:_root_\.)?(?:Lean\.Elab\.)?registerDerivingHandler\s+``([\w.']+)\s+([\w.']+)\s*$/.exec(
      source.slice(command.start, command.end).trim());
    if (!match) continue;
    const classes = command.uses.filter(name => name === match[1] || name.endsWith(`.${match[1]}`));
    const handlers = command.uses.filter(name => name === match[2] || name.endsWith(`.${match[2]}`));
    if (classes.length === 1 && handlers.length === 1 &&
        !classes[0]!.startsWith("_private.") && !handlers[0]!.startsWith("_private."))
      result.push({ className: classes[0]!, handler: handlers[0]! });
  }
  registrations.set(data, result);
  return result;
}

interface DerivingClause { start: number; classes: string[]; targets: string[] }
const clauses = new WeakMap<ConeModule, Map<number, DerivingClause>>();

function names(tokens: LeanToken[], data: ConeModule): string[] | undefined {
  if (!tokens.length || tokens.length % 2 === 0) return;
  if (tokens.some((token, i) => i % 2 ? token.text !== "," : !token.name)) return;
  return tokens.filter((_, i) => i % 2 === 0).map(token => {
    const ref = data.references?.find(ref => ref.start === token.start && ref.end === token.end);
    return ref && !ref.name.startsWith("_private.") ? `_root_.${ref.name}` : token.text;
  });
}

function derivingClauses(data: ConeModule, source: string): Map<number, DerivingClause> {
  const cached = clauses.get(data);
  if (cached) return cached;
  const result = new Map<number, DerivingClause>();
  const tokens = scanLeanSource(source).tokens;
  let cursor = 0;
  data.commands.forEach((command, index) => {
    while (tokens[cursor] && tokens[cursor]!.start < command.start) cursor++;
    const start = cursor;
    while (tokens[cursor] && tokens[cursor]!.start < command.end) cursor++;
    const body = tokens.slice(start, cursor);
    const positions = body.flatMap((token, i) => token.text === "deriving" ? [i] : []);
    // Nested/mutual declarations and arbitrary class expressions need a
    // fuller syntax transformation. Do not guess how to rewrite those.
    if (positions.length !== 1) return;
    const position = positions[0]!, tail = body.slice(position + 1);
    let classes: string[] | undefined, targets: string[] | undefined;
    if (position === 0 && tail[0]?.text === "instance") {
      const split = tail.findIndex(token => token.text === "for");
      if (split < 0) return;
      classes = names(tail.slice(1, split), data);
      targets = names(tail.slice(split + 1), data);
    } else {
      const types = body.slice(0, position).flatMap((token, i) =>
        ["structure", "inductive", "class"].includes(token.text) ? [i] : []);
      if (types.length !== 1) return;
      const token = body[types[0]! + 1];
      const declaration = token && data.declarations.find(d => d.command === index &&
        d.selection?.start === token.start && d.selection?.end === token.end);
      if (!declaration || declaration.name.startsWith("_private.")) return;
      classes = names(tail, data);
      targets = [`_root_.${declaration.name}`];
    }
    if (classes && targets) result.set(index, {
      start: body[position]!.start, classes, targets,
    });
  });
  clauses.set(data, result);
  return result;
}

/** Call the original handler directly after declaring its target types.
 * This avoids changing global initializer state or depending on an import
 * boundary that no longer exists in the single-file export. */
export function inlineConeDeriving(data: ConeModule, source: string, index: number, handlers: ConeDeriver[]): { start: number; text: string } | undefined {
  if (!handlers.length) return;
  const clause = derivingClauses(data, source).get(index);
  if (!clause) return;
  const used = new Set(data.declarations.filter(d => d.command === index).flatMap(d => d.dependencies));
  const resolved = clause.classes.map(spelling => {
    const parts = nameParts(spelling);
    if (parts[0] === "_root_") parts.shift();
    const candidates = handlers.filter(handler => used.has(handler.className) &&
      nameKey(nameParts(handler.className).slice(-parts.length)) === nameKey(parts));
    return candidates.length === 1 ? candidates[0] : undefined;
  });
  if (!resolved.some(Boolean)) return;
  const commands = clause.classes.map((name, i) => {
    const handler = resolved[i];
    if (!handler) return `deriving instance ${name} for ${clause.targets.join(", ")}`;
    return `-- Invoke the original deriving handler without a separate module import.\n` +
      `run_cmd do\n  unless ← _root_.${handler.handler} #[${clause.targets.map(target => `\`\`${target}`).join(", ")}] do\n` +
      `    throwError "Dependency cone: deriving handler declined the target types"`;
  });
  return { start: clause.start, text: commands.join("\n\n") };
}

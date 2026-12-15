// Lean's Init/Meta/Defs.lean: isIdFirst/isIdRest. In particular !, ?, primes
// and subscripts belong to the identifier; never link a truncated prefix.
const LETTER = "a-zA-Z_\\u00c0-\\u00d6\\u00d8-\\u00f6\\u00f8-\\u017f\\u0391-\\u039f\\u03a1-\\u03a2\\u03a4-\\u03a9\\u03b1-\\u03ba\\u03bc-\\u03fb\\u1f00-\\u1ffe\\u2100-\\u214f\\u{1d49c}-\\u{1d59f}";
const PART = `(?:[${LETTER}][${LETTER}0-9'!?\\u2080-\\u2089\\u2090-\\u209c\\u1d62-\\u1d6a\\u2c7c]*|«[^»\\r\\n]*»)`;
const NAME = new RegExp(`${PART}(?:\\.${PART})*`, "uy");
const COMPONENT = new RegExp(PART, "gu");
const RAW_STRING = /r(#+)?"/y;
// Lean.Parser.Basic.numberFnAux: underscores separate digits; a double dot
// starts range notation rather than the fractional part of a number.
const NUMBER = /(?:0[bB]_*[01](?:_*[01])*|0[oO]_*[0-7](?:_*[0-7])*|0[xX]_*[0-9a-fA-F](?:_*[0-9a-fA-F])*|[0-9](?:_*[0-9])*(?:\.(?!\.)(?:[0-9](?:_*[0-9])*)?)?(?:[eE][+-]?[0-9](?:_*[0-9])*)?)/y;
export function nameParts(text) {
    return [...text.matchAll(COMPONENT)].map(([part]) => part.startsWith("«") ? part.slice(1, -1) : part);
}
export function nameKey(parts) { return JSON.stringify(parts); }
/** First component of a dotted name, preserving escaped names and UTF-16
 * offsets. Only the compiler can tell whether this is a receiver variable. */
export function dottedIdentifierPrefix(token) {
    if (!token.name || token.name.length < 2)
        return;
    return identifierComponents(token)[0];
}
export function identifierComponents(token) {
    if (!token.name)
        return [];
    return [...token.text.matchAll(COMPONENT)].map(match => ({
        start: token.start + match.index, end: token.start + match.index + match[0].length,
    }));
}
/** Keep the lexical inventory unchanged for declaration parsing. Hover
 * queries additionally group adjacent symbols, so `<=` and custom `<+>`
 * operators get one decoration rather than one per character. */
export function leanHoverTokens(source) {
    const result = [];
    const delimiter = /^[()[\]{}⦃⦄⟨⟩,;]$/u;
    for (const token of source.tokens) {
        if (token.name || token.number) {
            result.push(token);
            continue;
        }
        if (delimiter.test(token.text))
            continue;
        const previous = result.at(-1);
        if (previous?.notation && previous.end === token.start) {
            previous.text += token.text;
            previous.end = token.end;
        }
        else
            result.push({ ...token, notation: true });
    }
    return result.filter(token => !token.notation || ![":", ":=", "=>", ".", "@", "#", "\\"].includes(token.text));
}
/** Names before an explicit binder colon, excluding `:=` and type names
 * on the preceding line. A binder introducer permits multiline name lists. */
export function typedBinderNames(tokens, index) {
    if (tokens[index]?.text !== ":" || tokens[index + 1]?.text === "=")
        return [];
    const commands = new Set(["def", "abbrev", "opaque", "constant", "axiom", "theorem", "lemma",
        "variable", "variables", "let", "letI", "let'", "letI'", "have", "haveI", "suffices", "fun"]);
    let before = index - 1;
    while (before >= 0 && tokens[before].name && !commands.has(tokens[before].text))
        before--;
    const multiline = ["(", "[", "{", "⦃", "∀", "∃", "fun", "variable", "variables"].includes(tokens[before]?.text ?? "");
    return tokens.slice(before + 1, index).filter(token => multiline || token.line === tokens[index - 1].line);
}
/** Comments nest. Strings (including raw strings), characters and syntax
 * quotations are data: no declarations or clickable references inside them. */
export function scanLeanSource(source) {
    const tokens = [];
    const comments = [];
    let index = 0;
    let line = 1;
    let lineStart = 0;
    let quotedDepth = 0;
    let lastCodeLine = 0;
    let leadingCommentLine;
    const code = () => { lastCodeLine = line; leadingCommentLine = undefined; };
    const token = (value) => {
        if (!quotedDepth)
            tokens.push({ ...value, leadingCommentLine });
    };
    const advance = (end) => {
        while (index < end)
            if (source[index++] === "\n") {
                line++;
                lineStart = index;
            }
    };
    while (index < source.length) {
        const start = index;
        if (/\s/u.test(source[index])) {
            advance(index + 1);
            continue;
        }
        if (source.startsWith("--", index)) {
            if (!quotedDepth && line > lastCodeLine)
                leadingCommentLine ??= line;
            const end = source.indexOf("\n", index + 2);
            advance(end < 0 ? source.length : end);
            if (!quotedDepth)
                comments.push({ start, end: index });
            continue;
        }
        if (source.startsWith("/-", index)) {
            if (source.startsWith("/-!", index))
                leadingCommentLine = undefined;
            else if (!quotedDepth && line > lastCodeLine)
                leadingCommentLine ??= line;
            let depth = 1;
            advance(index + 2);
            while (index < source.length && depth) {
                if (source.startsWith("/-", index)) {
                    depth++;
                    advance(index + 2);
                }
                else if (source.startsWith("-/", index)) {
                    depth--;
                    advance(index + 2);
                }
                else
                    advance(index + 1);
            }
            if (!quotedDepth)
                comments.push({ start, end: index });
            continue;
        }
        // Lean raw strings use r###"..."### (any number of hashes).
        RAW_STRING.lastIndex = index;
        const raw = RAW_STRING.exec(source);
        if (raw) {
            const delimiter = `"${raw[1] ?? ""}`;
            const end = source.indexOf(delimiter, index + raw[0].length);
            advance(end < 0 ? source.length : end + delimiter.length);
            code();
            continue;
        }
        // Apostrophes also occur in operators such as ⊕'. Only an actual
        // character literal may hide subsequent tokens.
        if (source[index] === '"' || (source[index] === "'" &&
            /^'(?:[^'\\\n]|\\(?:x[\da-fA-F]{2}|u[\da-fA-F]{4}|.))'/u.test(source.slice(index, index + 9)))) {
            const delimiter = source[index];
            advance(index + 1);
            while (index < source.length) {
                if (source[index] === "\\")
                    advance(Math.min(index + 2, source.length));
                else if (source[index] === delimiter) {
                    advance(index + 1);
                    break;
                }
                else
                    advance(index + 1);
            }
            code();
            continue;
        }
        if (source[index] === "`") {
            advance(index + 1);
            if (source[index] === "`")
                advance(index + 1);
            if (source[index] === "(") {
                quotedDepth++;
                advance(index + 1);
            }
            else {
                NAME.lastIndex = index;
                const quoted = NAME.exec(source);
                if (quoted)
                    advance(index + quoted[0].length);
            }
            code();
            continue;
        }
        NUMBER.lastIndex = index;
        const number = NUMBER.exec(source)?.[0];
        if (number) {
            token({ start, end: index + number.length, text: number, line, column: start - lineStart, number: true });
            advance(index + number.length);
            code();
            continue;
        }
        NAME.lastIndex = index;
        const identifier = NAME.exec(source)?.[0];
        if (identifier) {
            token({ start, end: index + identifier.length, text: identifier, line, column: start - lineStart, name: nameParts(identifier) });
            advance(index + identifier.length);
            code();
            continue;
        }
        const symbol = String.fromCodePoint(source.codePointAt(index));
        if (quotedDepth) {
            if (symbol === "(")
                quotedDepth++;
            if (symbol === ")")
                quotedDepth--;
        }
        else
            token({ start, end: index + symbol.length, text: symbol, line, column: start - lineStart });
        advance(index + symbol.length);
        code();
    }
    return { tokens, comments };
}
const DECLARATION = new Set(["def", "abbrev", "structure", "class", "inductive", "theorem", "lemma", "axiom", "opaque", "constant"]);
const MODIFIER = new Set(["private", "protected", "noncomputable", "unsafe", "partial", "nonrec", "public"]);
/** Inventory ordinary command declarations and namespace/section nesting.
 * Optionally visit identifier uses with their current namespace, sharing the
 * same command walk. Declaration names and scope labels are not references.
 * Does not invent names for fields, macros, `export`, or `where` helpers. */
export function leanDeclarations({ tokens }, reference, namespaceReference) {
    const result = [];
    const scopes = [];
    let namespace = [];
    let bodyNamespace;
    let commandColumn = 0;
    let depth = 0;
    let prefix = false;
    let startLine = 1;
    let isPrivate = false;
    for (let i = 0; i < tokens.length; i++) {
        const token = tokens[i];
        const text = token.text;
        const first = i === 0 || tokens[i - 1].line < token.line;
        const commandStart = first && !depth && (bodyNamespace === undefined || token.column <= commandColumn);
        if (commandStart)
            bodyNamespace = undefined;
        const visit = () => {
            // `.field` and `(term).field` need type information, not namespace lookup.
            if (token.name && tokens[i - 1]?.text !== ".")
                reference?.(token, bodyNamespace ?? namespace);
        };
        if (text === "open" && namespaceReference) {
            // Namespace operands precede any selective opening/hiding/renaming.
            // Stop at `in` and at a new command's indentation; selected declaration
            // names keep their compiler-provided links, never namespace guesses.
            for (let j = i + 1; j < tokens.length; j++) {
                const next = tokens[j];
                if (next.line > token.line && next.column <= commandColumn)
                    break;
                if (j === i + 1 && next.text === "scoped")
                    continue;
                if (next.text === "(") {
                    let selectionDepth = 1;
                    while (++j < tokens.length && selectionDepth) {
                        if (tokens[j].text === "(")
                            selectionDepth++;
                        if (tokens[j].text === ")")
                            selectionDepth--;
                    }
                    j--;
                    continue;
                }
                if (!next.name || ["in", "hiding", "renaming"].includes(next.text))
                    break;
                namespaceReference({ token: next, namespace: bodyNamespace ?? namespace,
                    kind: tokens[i + 1]?.text === "scoped" ? "scoped" : "open" });
            }
        }
        if (["(", "[", "{", "⦃"].includes(text)) {
            depth++;
            continue;
        }
        if ([")", "]", "}", "⦄"].includes(text)) {
            depth = Math.max(0, depth - 1);
            continue;
        }
        if (depth) {
            visit();
            continue;
        }
        if (commandStart && !prefix) {
            prefix = true;
            commandColumn = token.column;
            startLine = token.leadingCommentLine ?? token.line;
        }
        if (!prefix) {
            visit();
            continue;
        }
        if (text === "@" && tokens[i + 1]?.text === "[")
            continue;
        if (MODIFIER.has(text)) {
            if (text === "private")
                isPrivate = true;
            continue;
        }
        if (text === "namespace" || text === "section") {
            scopes.push({ namespace, kind: text });
            if (text === "namespace" && tokens[i + 1]?.name) {
                const parts = tokens[i + 1].name;
                namespace = parts[0] === "_root_" ? parts.slice(1) : [...namespace, ...parts];
                namespaceReference?.({ token: tokens[i + 1], namespace, kind: "namespace" });
            }
            if (tokens[i + 1]?.name && tokens[i + 1].line === token.line)
                i++;
        }
        else if (text === "end") {
            const scope = scopes.pop();
            if (scope?.kind === "namespace" && tokens[i + 1]?.name && tokens[i + 1].line === token.line)
                namespaceReference?.({ token: tokens[i + 1], namespace, kind: "end" });
            namespace = scope?.namespace ?? [];
            if (tokens[i + 1]?.name && tokens[i + 1].line === token.line)
                i++;
        }
        else if (DECLARATION.has(text) && tokens[i + 1]?.name) {
            const declared = tokens[i + 1];
            const parts = declared.name;
            const name = parts[0] === "_root_" ? parts.slice(1) : [...namespace, ...parts];
            result.push({ token: declared, startLine, name, private: isPrivate });
            // `def A.f` elaborates its signature/body in namespace A, even without
            // an explicit `namespace A` command. A new command ends that context.
            bodyNamespace = name.slice(0, -1);
            i++;
        }
        else if (text === "#" && tokens[i + 1]?.name) {
            i++; // The name in `#check`, `#eval`, etc. is a command, not a term.
        }
        prefix = false;
        isPrivate = false;
    }
    return result;
}
//# sourceMappingURL=lean-source.js.map
-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax834858.Oscillators.p10_not_conway  ←  Lax834858Proofs.Oscillators.p10_not_conway
-- Lax834858.Oscillators.p10_period  ←  Lax834858Proofs.Oscillators.p10_period
-- Lax834858.Oscillators.p10_period_minimal  ←  Lax834858Proofs.Oscillators.p10_period_minimal
-- Lax834858.Oscillators.p32_period  ←  Lax834858Proofs.Oscillators.p32_period

import Lean
import Init.Core
import Init.Prelude
import Init.Data.Cast
import Init.Data.Int.Basic
import Init.Data.List.Basic
import Init.Data.List.BasicAux
import Mathlib.Logic.Function.Iterate

set_option maxHeartbeats 0
set_option maxRecDepth 1000000
set_option Elab.async false

/- Portable base64/DEFLATE decoding for complete proof files. No external
   executable, filesystem access or network access is required.
   Format: https://www.rfc-editor.org/rfc/rfc1951.html -/
namespace LaxProofExport
open Lean

private def fromBase64 (text : String) : Except String ByteArray := do
  let mut out := ByteArray.emptyWithCapacity (text.utf8ByteSize * 3 / 4)
  let mut acc : UInt32 := 0
  let mut width := 0
  for b in text.toUTF8 do
    let c := b.toNat
    if c == 10 || c == 13 || c == 32 then continue
    if c == 61 then break
    let v ← if c ≥ 65 && c ≤ 90 then pure (c - 65)
      else if c ≥ 97 && c ≤ 122 then pure (c - 71)
      else if c ≥ 48 && c ≤ 57 then pure (c + 4)
      else if c == 43 then pure 62
      else if c == 47 then pure 63
      else throw "invalid base64 proof data"
    acc := (acc <<< 6) ||| v.toUInt32
    width := width + 6
    if width ≥ 8 then
      width := width - 8
      out := out.push (acc >>> width.toUInt32).toUInt8
  return out

private abbrev Bits := ReaderT ByteArray (StateT Nat (Except String))

private def bits (count : Nat) : Bits Nat := do
  let input ← read
  let offset ← get
  if offset + count > input.size * 8 then throw "truncated compressed proof"
  let mut value := 0
  for i in [:count] do
    let p := offset + i
    value := value ||| (((input[p / 8]!).toNat >>> (p % 8) &&& 1) <<< i)
  set (offset + count)
  return value

private abbrev Huffman := Std.HashMap Nat Nat

private def huffman (lengths : Array Nat) : Except String Huffman := do
  let mut counts := Array.replicate 16 0
  for length in lengths do
    if length > 15 then throw "invalid Huffman length"
    if length > 0 then counts := counts.set! length (counts[length]! + 1)
  let mut codes := Array.replicate 16 0
  let mut code := 0
  for width in [1:16] do
    code := (code + counts[width - 1]!) * 2
    if code + counts[width]! > 2 ^ width then throw "invalid Huffman tree"
    codes := codes.set! width code
  let mut tree : Huffman := {}
  for symbol in [:lengths.size] do
    let width := lengths[symbol]!
    if width > 0 then
      tree := tree.insert (2 ^ width + codes[width]!) symbol
      codes := codes.set! width (codes[width]! + 1)
  return tree

private def symbol (tree : Huffman) : Bits Nat := do
  let mut code := 0
  for width in [1:16] do
    code := code * 2 + (← bits 1)
    if let some value := tree[2 ^ width + code]? then return value
  throw "invalid Huffman code"

private def trees (kind : Nat) : Bits (Huffman × Huffman) := do
  if kind == 1 then
    let lengths := (Array.range 288).map fun i => if i < 144 then 8 else if i < 256 then 9 else if i < 280 then 7 else 8
    return (← huffman lengths, ← huffman (Array.replicate 32 5))
  if kind != 2 then throw "invalid compressed block"
  let literals := (← bits 5) + 257
  let distances := (← bits 5) + 1
  let count := (← bits 4) + 4
  let order := #[16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15]
  let mut lengths := Array.replicate 19 0
  for i in [:count] do lengths := lengths.set! order[i]! (← bits 3)
  let tree ← huffman lengths
  let mut codes : Array Nat := #[]
  while codes.size < literals + distances do
    let code ← symbol tree
    if code < 16 then codes := codes.push code
    else
      let (value, repeats) ← if code == 16 then do
          if codes.isEmpty then throw "missing repeated Huffman length"
          pure (codes.back!, (← bits 2) + 3)
        else if code == 17 then pure (0, (← bits 3) + 3)
        else if code == 18 then pure (0, (← bits 7) + 11)
        else throw "invalid repeated Huffman length"
      if codes.size + repeats > literals + distances then throw "too many Huffman lengths"
      for _ in [:repeats] do codes := codes.push value
  if codes[256]! == 0 then throw "missing end-of-block code"
  return (← huffman (codes.extract 0 literals), ← huffman (codes.extract literals codes.size))

private def inflate (limit : Nat) : Bits ByteArray := do
  let lengthBase := #[3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258]
  let lengthExtra := #[0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0]
  let distanceBase := #[1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577]
  let distanceExtra := #[0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13]
  let mut out := ByteArray.emptyWithCapacity limit
  let mut last := false
  while !last do
    last := (← bits 1) == 1
    let kind ← bits 2
    if kind == 0 then
      modify fun offset => (offset + 7) / 8 * 8
      let count ← bits 16
      let complement ← bits 16
      if count + complement != 65535 || out.size + count > limit then throw "invalid stored block"
      for _ in [:count] do out := out.push (← bits 8).toUInt8
    else
      let (literalTree, distanceTree) ← trees kind
      repeat
        let value ← symbol literalTree
        if value == 256 then break
        if value < 256 then
          if out.size == limit then throw "compressed proof exceeds its recorded size"
          out := out.push value.toUInt8
        else
          if value > 285 then throw "invalid match length"
          let length := lengthBase[value - 257]! + (← bits lengthExtra[value - 257]!)
          let d ← symbol distanceTree
          if d ≥ 30 then throw "invalid match distance"
          let distance := distanceBase[d]! + (← bits distanceExtra[d]!)
          if distance > out.size || out.size + length > limit then throw "invalid compressed proof match"
          for _ in [:length] do out := out.push out[out.size - distance]!
  if out.size != limit then throw "compressed proof size mismatch"
  return out

def unpack (text : String) (bytes : Nat) : Except String ByteArray := do
  if bytes > 2 * 1024 ^ 3 then throw "complete proof is too large"
  let input ← fromBase64 text
  let (output, _) ← ((inflate bytes).run input).run 0
  return output

end LaxProofExport

/- A compact, lossless representation of Lean kernel terms. Sharing matters:
   printing expanded proof terms can make a small compiled proof enormous.
   The decoder cannot introduce axioms. Every decoded declaration goes through
   Lean.addDecl, exactly as an ordinary elaborated definition or theorem does. -/
namespace LaxProofExport
open Lean

private def getChecked (xs : Array α) (i : Nat) : Except String α :=
  match xs[i]? with
  | some value => .ok value
  | none => .error s!"invalid proof reference {i}"

private def num (j : Json) (i : Nat) : Except String Nat :=
  j.getArrVal? i >>= Json.getNat?

private def str (j : Json) (i : Nat) : Except String String :=
  j.getArrVal? i >>= Json.getStr?

private def ref (xs : Array α) (j : Json) (i : Nat) : Except String α := do
  getChecked xs (← num j i)

private def refs (xs : Array α) (j : Json) (i : Nat) : Except String (List α) := do
  let values ← (← j.getArrVal? i).getArr?
  values.toList.mapM fun value => do getChecked xs (← value.getNat?)

private def binder (i : Nat) : Except String BinderInfo :=
  match i with
  | 0 => pure .default
  | 1 => pure .implicit
  | 2 => pure .strictImplicit
  | 3 => pure .instImplicit
  | _ => .error "invalid binder"

private abbrev ReadProof := ReaderT ByteArray (StateT Nat (Except String))

-- Unsigned LEB128, including arbitrarily large Lean literals.
private def nat : ReadProof Nat := do
  let bytes ← read
  let mut pos ← get
  let mut value := 0
  let mut shift := 0
  repeat
    let some b := bytes[pos]? | throw "truncated proof"
    pos := pos + 1
    value := value ||| ((b.toNat &&& 127) <<< shift)
    if b < 128 then break
    shift := shift + 7
  set pos
  return value

private def string : ReadProof String := do
  let len ← nat
  let pos ← get
  let bytes ← read
  if pos + len > bytes.size then throw "truncated proof string"
  let some text := String.fromUTF8? (bytes.extract pos (pos + len)) | throw "invalid proof string"
  set (pos + len)
  return text

private def back (xs : Array Expr) (offset : Nat) : Except String Expr := do
  if offset == 0 || offset > xs.size then throw "invalid expression reference"
  getChecked xs (xs.size - offset)

-- Keep the reference table borrowed during each read, so the outer loop
-- always has a unique array to extend, even in the Lean interpreter.
@[noinline] private def readExpr (names : Array Name) (levels : Array Level)
    (exprs : Array Expr) : ReadProof Expr := do
  let tag ← nat
  match tag with
    | 0 => pure <| .bvar (← nat)
    | 1 => pure <| .sort (← getChecked levels (← nat))
    | 2 => do
      let n ← getChecked names (← nat)
      let mut us := #[]
      for _ in [:(← nat)] do us := us.push (← getChecked levels (← nat))
      pure <| .const n us.toList
    | 3 | 4 => do
      let n ← getChecked names (← nat)
      let t ← back exprs (← nat)
      let b ← back exprs (← nat)
      let bi ← binder (← nat)
      pure <| if tag == 3 then .lam n t b bi else .forallE n t b bi
    | 5 => do
      let n ← getChecked names (← nat)
      let t ← back exprs (← nat)
      let v ← back exprs (← nat)
      pure <| .letE n t v (← back exprs (← nat)) ((← nat) == 1)
    | 6 => pure <| .lit (.natVal (← nat))
    | 7 => pure <| .lit (.strVal (← string))
    | 8 => pure <| .proj (← getChecked names (← nat)) (← nat) (← back exprs (← nat))
    | _ => pure <| .app (← back exprs (tag - 8)) (← back exprs (← nat))

private def readExprs (names : Array Name) (levels : Array Level) : ReadProof (Array Expr) := do
  let mut exprs : Array Expr := #[]
  let size := (← read).size
  while (← get) < size do
    let expr ← readExpr names levels exprs
    exprs := exprs.push expr
  return exprs

def decode (bytes : ByteArray) : Except String (Array Declaration) := do
  let (header, pos) ← (string.run bytes).run 0
  let data ← Json.parse header
  let mut names : Array Name := #[.anonymous]
  for j in ← (← data.getArrVal? 0).getArr? do
    let parent ← ref names j 1
    let name : Name ← match ← str j 0 with
      | "s" => pure <| .str parent (← str j 2)
      | "n" => pure <| .num parent (← num j 2)
      | _ => .error "invalid name"
    names := names.push name
  let mut levels : Array Level := #[]
  for j in ← (← data.getArrVal? 1).getArr? do
    let level : Level ← match ← str j 0 with
      | "z" => pure .zero
      | "s" => pure <| .succ (← ref levels j 1)
      | "m" => pure <| .max (← ref levels j 1) (← ref levels j 2)
      | "i" => pure <| .imax (← ref levels j 1) (← ref levels j 2)
      | "p" => pure <| .param (← ref names j 1)
      | _ => .error "invalid universe"
    levels := levels.push level
  let (exprs, _) ← ((readExprs names levels).run bytes).run pos
  let mut declarations := #[]
  for j in ← (← data.getArrVal? 2).getArr? do
    let kind ← str j 0
    let declaration ← if kind == "i" then do
      let params ← refs names j 1
      let nparams ← num j 2
      let types ← (← (← j.getArrVal? 3).getArr?).toList.mapM fun t => do
        let ctors ← (← (← t.getArrVal? 2).getArr?).toList.mapM fun c => do
          pure ({ name := ← ref names c 0, type := ← ref exprs c 1 } : Constructor)
        pure ({ name := ← ref names t 0, type := ← ref exprs t 1, ctors } : InductiveType)
      pure <| Declaration.inductDecl params nparams types false
    else do
      let name ← ref names j 1
      let levelParams ← refs names j 2
      let type ← ref exprs j 3
      let value ← ref exprs j 4
      match kind with
      | "t" => pure <| Declaration.thmDecl { name, levelParams, type, value }
      | "o" => pure <| Declaration.opaqueDecl { name, levelParams, type, value, isUnsafe := false }
      | "d" => do
        let hints : ReducibilityHints ← match ← str j 5 with
          | "a" => pure ReducibilityHints.abbrev
          | "o" => pure ReducibilityHints.opaque
          | "r" => pure <| ReducibilityHints.regular (← num j 6).toUInt32
          | _ => .error "invalid reducibility hints"
        pure <| Declaration.defnDecl { name, levelParams, type, value, hints, safety := .safe }
      | _ => .error "invalid declaration (axioms are not supported)"
    declarations := declarations.push declaration
  return declarations

end LaxProofExport

run_elab do
  let data ← Lean.ofExcept <| LaxProofExport.unpack r#"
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
"# 3428
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax834858».«Oscillators».«p10_not_conway»
#check «Lax834858».«Oscillators».«p10_period»
#check «Lax834858».«Oscillators».«p10_period_minimal»
#check «Lax834858».«Oscillators».«p32_period»

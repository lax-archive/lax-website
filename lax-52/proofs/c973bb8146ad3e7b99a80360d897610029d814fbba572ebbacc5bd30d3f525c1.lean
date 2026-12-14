-- Lax complete proof
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax52.WordStructure.existsUnique_wordStructure  ←  Lax52Proofs.existsUnique_wordStructure_proof

import Lean
import Init.Core
import Init.Prelude
import Init.Data.NeZero
import Init.Data.Zero
import Mathlib.Logic.ExistsUnique
import Mathlib.ModelTheory.Basic
import Init.Data.Fin.Basic
import Init.Data.Nat.Basic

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
"# 6904
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax52».«WordStructure».«existsUnique_wordStructure»

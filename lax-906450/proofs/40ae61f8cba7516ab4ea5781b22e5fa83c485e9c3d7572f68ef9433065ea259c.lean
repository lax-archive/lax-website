-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax906450.Deficiency.partition_of_maximum  ←  Lax906450Proofs.Deficiency.partition_of_maximum

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Order.Disjoint
import Mathlib.Order.Notation
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Init.Data.Nat.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Disjoint
import Mathlib.Data.Finset.Empty
import Mathlib.Data.Finset.SDiff
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Order.BooleanAlgebra.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Data.Finset.Lattice.Basic
import Mathlib.Data.Finset.Lattice.Lemmas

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
"# 30804
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax906450».«Deficiency».«partition_of_maximum»

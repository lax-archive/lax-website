-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax537589.GreenSlice.c19_slice_discriminant_lower  ←  Lax537589Proofs.GreenSlice.c19_slice_discriminant_lower_proof

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.NeZero
import Init.Data.Zero
import Mathlib.Order.Basic
import Mathlib.Order.Lattice
import Init.Data.Int.Basic
import Init.Data.Nat.Basic
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Basic
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Nat.Init
import Mathlib.Data.Real.Basic
import Mathlib.Data.Real.Star
import Mathlib.Order.Defs.LinearOrder
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.CancelDenoms.Core
import Mathlib.Tactic.Linarith.Lemmas
import Mathlib.Tactic.Linarith.Preprocessing
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Ineq
import Mathlib.Tactic.NormNum.Inv
import Mathlib.Tactic.NormNum.Pow
import Mathlib.Tactic.NormNum.Result
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.Ring.Common
import Mathlib.Algebra.GroupWithZero.Units.Basic
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Algebra.Order.Floor.Defs
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.GroupWithZero.Defs
import Mathlib.Algebra.Order.Monoid.Defs
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Order.Star.Basic
import Mathlib.Algebra.Order.Star.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Group.Unbundled.Abs
import Mathlib.Algebra.Order.Group.Unbundled.Basic
import Mathlib.Algebra.Order.Monoid.Unbundled.Defs
import Mathlib.Algebra.Order.Ring.Unbundled.Basic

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
"# 44937
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax537589».«GreenSlice».«c19_slice_discriminant_lower»

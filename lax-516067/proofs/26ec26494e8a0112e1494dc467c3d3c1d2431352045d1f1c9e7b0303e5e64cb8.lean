-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax516067.CongruentCurveTrace.a_p_eq_zero_of_dvd  ←  Lax516067Proofs.CongruentCurveTrace.a_p_eq_zero_of_dvd
-- Lax516067.CongruentCurveTrace.a_p_eq_zero_of_mod_four_eq_three  ←  Lax516067Proofs.CongruentCurveTrace.a_p_eq_zero_of_mod_four_eq_three
-- Lax516067.CongruentCurveTrace.a_p_sq_eq_a_p_one_sq  ←  Lax516067Proofs.CongruentCurveTrace.a_p_sq_eq_a_p_one_sq
-- Lax516067.OddCharacterSum.sum_quadraticChar_comp_eq_zero_of_odd  ←  Lax516067Proofs.OddCharacterSum.sum_quadraticChar_comp_eq_zero_of_odd

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Data.NeZero
import Init.Data.Zero
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Logic.Basic
import Mathlib.Order.Lattice
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Init.Data.Nat.Basic
import Mathlib.Algebra.CharP.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Group.EvenFunction
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Parity
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Int.ConditionallyCompleteOrder
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Init
import Mathlib.Data.SetLike.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Logic.Equiv.Defs
import Mathlib.NumberTheory.LegendreSymbol.ZModChar
import Mathlib.NumberTheory.MulChar.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Defs
import Mathlib.Order.ConditionallyCompletePartialOrder.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.Linarith.Lemmas
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Ineq
import Mathlib.Tactic.NormNum.Pow
import Mathlib.Tactic.NormNum.Result
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.Ring.Common
import Mathlib.Tactic.Ring.RingNF
import Init.Data.Int.DivMod.Basic
import Init.Data.Int.DivMod.Bootstrap
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Equiv.Basic
import Mathlib.Algebra.Group.Hom.Defs
import Mathlib.Algebra.Group.Int.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.GroupWithZero.Units.Equiv
import Mathlib.Algebra.Order.Group.Defs
import Mathlib.Algebra.Order.Group.Int
import Mathlib.Algebra.Order.GroupWithZero.Canonical
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Algebra.Ring.Int.Defs
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Int.Order.Basic
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.NumberTheory.LegendreSymbol.QuadraticChar.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs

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
"# 36902
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax516067».«CongruentCurveTrace».«a_p_eq_zero_of_dvd»
#check «Lax516067».«CongruentCurveTrace».«a_p_eq_zero_of_mod_four_eq_three»
#check «Lax516067».«CongruentCurveTrace».«a_p_sq_eq_a_p_one_sq»
#check «Lax516067».«OddCharacterSum».«sum_quadraticChar_comp_eq_zero_of_odd»

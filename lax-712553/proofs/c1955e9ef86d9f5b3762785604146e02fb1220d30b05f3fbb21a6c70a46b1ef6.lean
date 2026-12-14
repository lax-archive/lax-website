-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax712553.Involution.even_card_of_fixedPointFree_involution  ←  Lax712553Proofs.Involution.even_card_of_fixedPointFree_involution
-- Lax712553.QuadraticTwist.a_p_twist  ←  Lax712553Proofs.QuadraticTwist.a_p_twist
-- Lax712553.TunnellParity.even_card_solutions  ←  Lax712553Proofs.TunnellParity.even_card_solutions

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
import Mathlib.Data.SProd
import Mathlib.Logic.Basic
import Mathlib.Order.Lattice
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.Nat.Basic
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Group.Even
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Algebra.Ring.Commute
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Empty
import Mathlib.Data.Finset.Erase
import Mathlib.Data.Finset.Filter
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Int.Interval
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Init
import Mathlib.Data.Prod.Basic
import Mathlib.Data.SetLike.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Logic.Equiv.Defs
import Mathlib.NumberTheory.MulChar.Basic
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Result
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.Ring.Common
import Mathlib.Tactic.Ring.RingNF
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Hom.Defs
import Mathlib.Algebra.Group.Int.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.GroupWithZero.Units.Equiv
import Mathlib.Algebra.Order.GroupWithZero.Canonical
import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Algebra.Ring.Int.Defs
import Mathlib.Algebra.Ring.Int.Parity
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.NumberTheory.LegendreSymbol.QuadraticChar.Basic
import Mathlib.Order.Interval.Finset.Defs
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
"# 45465
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax712553».«Involution».«even_card_of_fixedPointFree_involution»
#check «Lax712553».«QuadraticTwist».«a_p_twist»
#check «Lax712553».«TunnellParity».«even_card_solutions»

-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax330177.ElapsedEq.elapsed_eq  ←  Lax330177Proofs.UniformCosts.elapsed_eq
-- Lax330177.OptimaExist.optima_exist  ←  Lax330177Proofs.OptimalPaths.optima_exist
-- Lax330177.UnitOptima.unit_optima  ←  Lax330177Proofs.UniformCosts.unit_optima
-- Lax330177.ZeroOptima.zero_optima  ←  Lax330177Proofs.UniformCosts.zero_optima

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.SizeOf
import Init.Data.Cast
import Init.Data.Function
import Init.Data.NeZero
import Init.Data.Zero
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Order.Basic
import Mathlib.Order.Lattice
import Mathlib.Order.Nat
import Init.Data.Fin.Basic
import Init.Data.Fin.Lemmas
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.Nat.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Algebra.Order.SuccPred
import Mathlib.Data.Fin.SuccPred
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Empty
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.SuccPred
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.IsEmpty.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Filter.Extr
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Order.Group.Nat
import Mathlib.Algebra.Order.GroupWithZero.Canonical
import Mathlib.Algebra.Order.Monoid.Defs
import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Algebra.Order.Sub.Basic
import Mathlib.Algebra.Order.Sub.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.Defs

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
"# 40000
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax330177».«ElapsedEq».«elapsed_eq»
#check «Lax330177».«OptimaExist».«optima_exist»
#check «Lax330177».«UnitOptima».«unit_optima»
#check «Lax330177».«ZeroOptima».«zero_optima»

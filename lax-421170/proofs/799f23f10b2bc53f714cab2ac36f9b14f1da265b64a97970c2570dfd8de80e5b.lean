-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax421170.IndependenceBound.indepNum_le_annihilationNumber  ←  Lax421170Proofs.indepNum_le_annihilationNumber

import Lean
import Init.Classical
import Init.Core
import Init.GetElem
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Data.Zero
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Order.Basic
import Mathlib.Order.Disjoint
import Mathlib.Order.Lattice
import Mathlib.Order.RelClasses
import Mathlib.Order.SetNotation
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Init.Data.List.Erase
import Init.Data.Nat.Basic
import Init.Data.Order.Lemmas
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Disjoint
import Mathlib.Data.Finset.Empty
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sym
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Sets
import Mathlib.Data.Multiset.AddSub
import Mathlib.Data.Multiset.Defs
import Mathlib.Data.Multiset.MapFold
import Mathlib.Data.Multiset.OrderedMonoid
import Mathlib.Data.Multiset.Sort
import Mathlib.Data.Multiset.ZeroCons
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.CoeSort
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Disjoint
import Mathlib.Data.SetLike.Basic
import Mathlib.Data.Sym.Sym2
import Mathlib.Logic.Function.Defs
import Mathlib.Order.BooleanAlgebra.Basic
import Mathlib.Order.BooleanAlgebra.Set
import Mathlib.Order.BoundedOrder.Basic
import Mathlib.Order.Bounds.Defs
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Heyting.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Order.Group.Multiset
import Mathlib.Algebra.Order.Group.Nat
import Mathlib.Algebra.Order.Monoid.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.BigOperators.Group.Multiset.Defs
import Mathlib.Algebra.Order.Monoid.Canonical.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.Basic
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
"# 18470
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax421170».«IndependenceBound».«indepNum_le_annihilationNumber»

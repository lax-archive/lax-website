-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax3.NeighborhoodCoverBound.exists_neighborhoodCover_degree_wcol  ←  Lax3Proofs.CoverConstruction.exists_neighborhoodCover_degree_wcol
-- Lax3.OrderedNeighborhoodCover.isNeighborhoodCover_wreach  ←  Lax3Proofs.CoverConstruction.isNeighborhoodCover_wreach

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Data.Zero
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Order.Lattice
import Mathlib.Order.SetNotation
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Equiv.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Fin.Basic
import Mathlib.Order.Lattice.Nat
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Algebra.Order.GroupWithZero.Canonical
import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Decomp
import Mathlib.Combinatorics.SimpleGraph.Walk.Operations
import Mathlib.Data.Set.Finite.Basic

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
"# 17034
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax3».«NeighborhoodCoverBound».«exists_neighborhoodCover_degree_wcol»
#check «Lax3».«OrderedNeighborhoodCover».«isNeighborhoodCover_wreach»

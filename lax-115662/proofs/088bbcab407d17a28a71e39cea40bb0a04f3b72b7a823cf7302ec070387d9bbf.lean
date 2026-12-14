-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax115662.BPPSubsetPP.BPP_subset_PP  ←  Lax115662Proofs.BPP_subset_PP
-- Lax115662.OneSidedSubsetBPP.RP_union_coRP_subset_BPP  ←  Lax115662Proofs.RP_union_coRP_subset_BPP
-- Lax115662.ZPPSubsetBPP.ZPP_subset_BPP  ←  Lax115662Proofs.ZPP_subset_BPP
-- Lax115662.ZPPSubsetOneSided.ZPP_subset_RP_inter_coRP  ←  Lax115662Proofs.ZPP_subset_RP_inter_coRP

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Bool
import Init.Data.Cast
import Init.Data.Zero
import Mathlib.Order.Basic
import Mathlib.Order.Notation
import Init.Data.Int.Basic
import Init.Data.List.OfFn
import Init.Data.Nat.Basic
import Init.Data.Option.Basic
import Init.Data.Option.Lemmas
import Init.Data.Rat.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.Rat
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Basic
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.Order.ZeroLEOne
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Algebra.Ring.Rat
import Mathlib.Computability.TuringMachine.PostTuringMachine
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Filter
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.Nat.Init
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Operations
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Embedding.Basic
import Mathlib.Order.BooleanAlgebra.Basic
import Mathlib.Order.BooleanAlgebra.Set
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Ineq
import Mathlib.Tactic.NormNum.Inv
import Mathlib.Tactic.NormNum.Result
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.GroupWithZero.Units.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.GroupWithZero.Defs
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Order.Ring.Rat
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Normed.Field.Basic
import Mathlib.Analysis.Normed.Field.Lemmas
import Mathlib.Analysis.Normed.Ring.Basic
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Basic
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.Order.Ring.Unbundled.Rat
import Mathlib.Data.Nat.Cast.Order.Basic
import Mathlib.Data.Nat.Cast.Order.Ring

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
"# 20024
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax115662».«BPPSubsetPP».«BPP_subset_PP»
#check «Lax115662».«OneSidedSubsetBPP».«RP_union_coRP_subset_BPP»
#check «Lax115662».«ZPPSubsetBPP».«ZPP_subset_BPP»
#check «Lax115662».«ZPPSubsetOneSided».«ZPP_subset_RP_inter_coRP»

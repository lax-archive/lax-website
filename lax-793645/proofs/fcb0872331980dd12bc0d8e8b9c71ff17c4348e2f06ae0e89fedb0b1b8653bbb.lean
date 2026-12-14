-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax793645.AffinePointMatrices.mem_span_pointSquare_iff  ←  Lax793645Proofs.Manuscript.AffinePointMatrices.mem_span_pointSquare_iff
-- Lax793645.TriangleFreeHoles.triangle_free  ←  Lax793645Proofs.Manuscript.TriangleFreeHoles.triangle_free

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.AC
import Init.Data.Function
import Init.Data.Zero
import Mathlib.Algebra.NeZero
import Init.Data.Nat.Basic
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.NeZero
import Mathlib.Algebra.Module.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Empty
import Mathlib.Data.Finset.Insert
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Option.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Operations
import Mathlib.Data.SetLike.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.GroupTheory.SpecificGroups.Cyclic
import Mathlib.LinearAlgebra.Matrix.Defs
import Mathlib.LinearAlgebra.Span.Defs
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.IsEmpty.Defs
import Mathlib.Algebra.Group.Action.Defs
import Mathlib.Algebra.Group.Action.Pi
import Mathlib.Algebra.GroupWithZero.Action.Defs
import Mathlib.Algebra.Module.Submodule.Defs
import Mathlib.Algebra.Notation.Pi.Defs
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.GroupTheory.SpecificGroups.Cyclic.Basic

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
ksNkgFxxmBSQaw6TA3KDHyy3HMD/AQ==
"# 32934
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax793645».«AffinePointMatrices».«mem_span_pointSquare_iff»
#check «Lax793645».«TriangleFreeHoles».«triangle_free»

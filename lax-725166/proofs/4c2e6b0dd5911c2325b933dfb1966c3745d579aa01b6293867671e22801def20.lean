-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax725166.C19CoupledPhaseGap.phaseOmegaSquared_positive  ←  Lax725166Proofs.C19CoupledPhaseGap.phaseOmegaSquared_positive
-- Lax725166.C19CoupledPhaseGap.structureFactor_nonnegative  ←  Lax725166Proofs.C19CoupledPhaseGap.structureFactor_nonnegative

import Lean
import Init.Core
import Init.Prelude
import Init.Data.Zero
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
import Mathlib.Algebra.Ring.Parity
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Data.Nat.Init
import Mathlib.Data.Real.Basic
import Mathlib.Data.Real.Star
import Mathlib.Order.Defs.LinearOrder
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.Linarith.Lemmas
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Result
import Mathlib.Tactic.Positivity.Core
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.Ring.Common
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.GroupWithZero.Defs
import Mathlib.Algebra.Order.Monoid.Defs
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Order.Ring.Basic
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Order.Star.Basic
import Mathlib.Algebra.Order.Star.Real
import Mathlib.Analysis.Normed.Field.Basic
import Mathlib.Analysis.Normed.Ring.Basic
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.Order.Group.Unbundled.Abs
import Mathlib.Algebra.Order.Group.Unbundled.Basic
import Mathlib.Algebra.Order.Monoid.Unbundled.Basic
import Mathlib.Algebra.Order.Monoid.Unbundled.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.ExistsOfLE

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
"# 12218
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax725166».«C19CoupledPhaseGap».«phaseOmegaSquared_positive»
#check «Lax725166».«C19CoupledPhaseGap».«structureFactor_nonnegative»

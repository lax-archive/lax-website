-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax853056.FiniteTime.iterationError_finite_time_bound  ←  Lax853056Proofs.FiniteTime.iterationError_finite_time_bound_proof

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Data.Zero
import Init.Data.Int.Basic
import Init.Data.Nat.Basic
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.Order.ZeroLEOne
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Data.Nat.Init
import Mathlib.Data.Real.Basic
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
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.Basic
import Mathlib.Algebra.Order.Monoid.Unbundled.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.ExistsOfLE
import Mathlib.Algebra.Order.Ring.Unbundled.Basic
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
aJ56tntKPS+Zr54tFjSD9v8A
"# 14075
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax853056».«FiniteTime».«iterationError_finite_time_bound»

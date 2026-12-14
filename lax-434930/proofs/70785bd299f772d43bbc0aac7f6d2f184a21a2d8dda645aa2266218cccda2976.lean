-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax434930.BasicProperties.L_subset_NL  ←  Lax434930Proofs.BasicProperties.L_subset_NL
-- Lax434930.Certificates.pair_injective  ←  Lax434930Proofs.Certificates.pair_injective
-- Lax434930.Certificates.pair_length  ←  Lax434930Proofs.Certificates.pair_length
-- Lax434930.Certificates.unpair_pair  ←  Lax434930Proofs.Certificates.unpair_pair
-- Lax434930.ComplementClosure.closed_under_complement  ←  Lax434930Proofs.closed_under_complement

import Lean
import Init.Core
import Init.GetElem
import Init.Prelude
import Init.SimpLemmas
import Batteries.Control.AlternativeMonad
import Init.Control.Basic
import Init.Data.Cast
import Init.Data.Function
import Init.Data.Zero
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Computability.Encoding
import Mathlib.Order.Notation
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Init.Data.Nat.Basic
import Init.Data.Nat.Lemmas
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Ring.Nat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.List.Monad
import Mathlib.Data.Nat.Log
import Mathlib.Data.Prod.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Operations
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Equiv.Bool
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Function.Basic
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Polynomial.Eval.Defs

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
"# 21454
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax434930».«BasicProperties».«L_subset_NL»
#check «Lax434930».«Certificates».«pair_injective»
#check «Lax434930».«Certificates».«pair_length»
#check «Lax434930».«Certificates».«unpair_pair»
#check «Lax434930».«ComplementClosure».«closed_under_complement»

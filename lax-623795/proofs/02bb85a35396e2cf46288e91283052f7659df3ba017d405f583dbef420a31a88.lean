-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax623795.TemporalExploration.reachableVertexSet_ssubset_next  ←  Lax623795Proofs.reachableVertexSet_ssubset_next

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Cast
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Lattice
import Batteries.Data.List.Basic
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.List.Basic
import Init.Data.List.Lemmas
import Init.Data.Nat.Basic
import Init.Data.Option.Instances
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Dart
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.Nat.Basic
import Mathlib.Data.PNat.Notation
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.BooleanAlgebra
import Mathlib.Data.Set.Defs
import Mathlib.Order.CompleteLattice.Defs
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic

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
WurFy6ba6r8WnUkPvySpHX5Jcg/w/wA=
"# 22413
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax623795».«TemporalExploration».«reachableVertexSet_ssubset_next»

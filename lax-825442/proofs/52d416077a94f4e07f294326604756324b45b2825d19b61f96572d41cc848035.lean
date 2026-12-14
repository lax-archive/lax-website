-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax825442.EquivalentEquivalence.equivalent_equivalence  ←  Lax825442Proofs.EquivalentEquivalence.equivalent_equivalence
-- Lax825442.IncomparableProperties.incomparable_symmetric_irreflexive  ←  Lax825442Proofs.IncomparableProperties.incomparable_symmetric_irreflexive
-- Lax825442.RelationClassification.relationClassification  ←  Lax825442Proofs.RelationClassification.relationClassification
-- Lax825442.StrictlyBoundsOrder.strictlyBounds_strictOrder  ←  Lax825442Proofs.StrictlyBoundsOrder.strictlyBounds_strictOrder

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.PropLemmas
import Mathlib.Computability.Partrec
import Mathlib.Logic.Denumerable
import Mathlib.Order.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.Primrec.Basic
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Nat.Basic
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Defs.Unbundled
import Mathlib.Order.Monotone.Defs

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
/lgbVnPUM+9YDOoiOPgf
"# 13150
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax825442».«EquivalentEquivalence».«equivalent_equivalence»
#check «Lax825442».«IncomparableProperties».«incomparable_symmetric_irreflexive»
#check «Lax825442».«RelationClassification».«relationClassification»
#check «Lax825442».«StrictlyBoundsOrder».«strictlyBounds_strictOrder»

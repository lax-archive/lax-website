-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax503819.PositiveGames.definable_iff_bounded_games  ←  Lax503819Proofs.Definability.bounded_game_characterization
-- Lax503819.PositiveGames.survives_iff_formulas  ←  Lax503819Proofs.Games.game_formula_correspondence

import Lean
import Init.BinderNameHint
import Init.Classical
import Init.Core
import Init.GetElem
import Init.Prelude
import Init.PropLemmas
import Init.SimpLemmas
import Init.Data.Bool
import Init.Data.Zero
import Mathlib.Algebra.NeZero
import Mathlib.Computability.Language
import Mathlib.Data.SProd
import Mathlib.Logic.Basic
import Mathlib.Order.RelClasses
import Mathlib.Tactic.Push
import Init.Data.Fin.Basic
import Init.Data.List.Basic
import Init.Data.List.Lemmas
import Init.Data.List.OfFn
import Init.Data.Nat.Basic
import Init.Data.Nat.Lemmas
import Init.Data.Nat.MinMax
import Init.Data.Order.Lemmas
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Order.IsBotOne
import Mathlib.Data.Finset.Dedup
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sets
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.IsEmpty.Defs
import Mathlib.Order.Defs.LinearOrder
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Order.Fin.Basic
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Order.GroupWithZero.Canonical
import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Data.Fin.Tuple.Basic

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
"# 54446
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax503819».«PositiveGames».«definable_iff_bounded_games»
#check «Lax503819».«PositiveGames».«survives_iff_formulas»

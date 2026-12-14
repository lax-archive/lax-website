-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax242665.InfinitelyManyPrimes.exists_prime_gt  ←  Lax242665Proofs.InfinitelyManyPrimes.exists_prime_gt
-- Lax242665.PrimeDivisor.exists_prime_dvd  ←  Lax242665Proofs.PrimeDivisor.exists_prime_dvd

import Lean
import Init.Core
import Init.Prelude
import Init.Data.Cast
import Init.Omega.Coeffs
import Init.Omega.Constraint
import Init.Omega.Int
import Init.Omega.LinearCombo
import Init.Data.Int.Basic
import Init.Data.Int.Lemmas
import Init.Data.Int.Order
import Init.Data.Nat.Basic
import Init.Data.Nat.Dvd
import Init.Data.Nat.Lemmas
import Init.Data.Int.DivMod.Basic
import Init.Data.Nat.Div.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Prime.Defs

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
gvg/
"# 6407
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax242665».«InfinitelyManyPrimes».«exists_prime_gt»
#check «Lax242665».«PrimeDivisor».«exists_prime_dvd»

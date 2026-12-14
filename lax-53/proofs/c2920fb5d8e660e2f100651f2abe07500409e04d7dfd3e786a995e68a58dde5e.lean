-- Lax complete proof
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax53.Determinization.exists_deterministic_equivalent  ←  Lax53Proofs.Determinization.exists_deterministic_equivalent_proof

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Mathlib.Logic.ExistsUnique
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Filter
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic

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
fXl5gBXVlX599956r76qV29p1qiRpE3otHkJb+9+yYTE0ZjRmMVsMxN+DoPQNJ1Ao92NEzKZCfuOgCCyiSDIvoigEWVVEAVBEWURaBYRERBFokZk+Xmru1+/
Xhj+aKrq3Hv2+51z7juR6tatW2F1YTQWLRxQeE+04fmuHn9KJxveE9HCX/Wo/GNZr99UlZU1fEw2fLyl7319etxbVtNASEUL+/0xj9WvB/a7t3/fvA/V3ofq
2ysqawbeV5ZHaPmlfultZT0revW4t2/Zj+/PI7b+tapHZb70Hg3P8US0sPuPcm/JaGH3isqasqrKHjnd4qloYfc+A8u998rCaDwdjTVy+nmPfBNbWlXWt3ce
PV+NZLQw33OJeLSwsn+vfDtvyXvu2aeib6+qssqmjmnG664eleUDepTn8/h1Ywhi0cIH8oKnN9wyoKZ/vx41/XOMEtloYYuPsWjh3TlJsWaBrKnqUVldUVPR
ZPk/92/ihR49e5bdV5PPouWupBe7mrKqfhWVFdU1FT3z9v+suSN+XdOjpqw67+uP/1RRXVP928qK+wfkW5+fAo35kExpBQY0cf29ZX37/1fe6gHd43lv/frX
VDyQz7gmf29VWc9WItW9ok/e11/+sqp/ryYCq8p6/iJnfToeLSzvnx/cJvJzOZRu4n7Np2eP6rLqX+Q7Pz+LtFd/NaCy+jc53unSaGG/HjU9+zQRMKB7oslb
Mu/tTw3PmSaHJZNsBgiZVGtJVVkYzaSjyZJ0Jh1PxTMlDYszdafq1po/5ZaVROPJBnJpc+bZazAvibVkXhJvylx/SjQ9xSXJaDKZJzjVsC7dTHBJ5lqCS1oR
XNpScLap4NJYNJlpdG5eGOLNHVqavIbo0lRL0aXpFqJLM81El0SziYbUSeXHsjTbTHQ2dg3R2XhL0dlEC9HZZFPR2VQ02xBbnYHdcxmdKWm2siEL6p9Tjc/Z
VKPf6g58PlhW9sp7q8g/AC3h5xbvS3X+p74tsbO6rOYXvfPePQ/9sqp//965nfFYaR5s/blHPqLFY9loYXVN2X35elVW5xSJx+NNio+uRa2J0HnRmghdi+Kp
aCJVki1JJ1OJZG5Dy1SIx5vlQjxeEs1z5+0VldVleZplo4W9K/rWlFXlg2m+u39W1u/esqrqPhU56+KJRLSwX1m/psXnroo/ljWuSNV5oJXNWqImNdsSixbe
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
"# 15149
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax53».«Determinization».«exists_deterministic_equivalent»

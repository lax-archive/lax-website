-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax842588.Determinization.exists_deterministic_equivalent  ←  Lax842588Proofs.Determinization.exists_deterministic_equivalent_proof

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
fXl5gBTVtX59997qrq+qq5dhjRpJxgSC6YTepzt5IfFpkqcxiSZ5Kz/DQxiGSWDQmcEXsrzHviMgiGwim+yLCBpRVgVREBRRFoFhUREBUSRqRJaft2amp2ch
/DFU1bn37Pc759yel+7WrVtxVXE0Fi0eUHxPtP75zh5/yKYS6Wy2/lsiWvyrHhW/L+31m8rS0vqPyfqPt/S9r0+Pe0ur6wmpaHG/3xew+/XAfvf271vwocr7
UPWT8orqgfeVFhCaf6lbeltpz/JePe7tW/rj+wuILX+t7FFRKL1H/XM8ES3u/qP8WzJa3L28orq0sqJHXrd4Klrcvc/AMu+9ojgaT0djDZx+0aPQxOZWlfbt
XUAvVCMZLS70XCIeLa7o36vQzlsKnnv2Ke/bq7K0orFjmvC6s0dF2YAeZYU8ft0Qgli0+IGC4OkNtwyo7t+vR3X/PKNELlrc7GMsWnx3XlKsSSCrK3tUVJVX
lzda/s/9G3mhR8+epfdVF7Jovivpxa66tLJfeUV5VXV5z4L9P2/qiF9X96gurSr4+uM/lFdVV/1rRfn9AwqtL0yBhnxIprQCAxq5/t7Svv3/p2D1gO7xgrd+
/avLHyhkXF24t7K0ZwuR6l7ep+DrXXdV9u/VSGBlac9f5q1Px6PFZf0Lg9tIfj6H0o3cr/n07FFVWvXLQucXZpH26q8GVFT9Js87nY0W9+tR3bNPIwEDuica
vSUL3v5Q/5xpdFgyyRZAIZNqKbEqiqOZdDRZks6k46l4pqR+cab2ZN1a/Yf8spJoPFlPzrYkIHcNASWx5gJK4o0F6E+Jxqe5JBlNJguEp+rXpVsQXpK5lvCS
FoRnmwvPNRaejUWTmQZHF4Qk3pJzs8lriM+mmovPppuJz2aaiC+J5hL1qZQqjG0214L4XOwa4nPx5uJziWbic8nG4nOpaK4+1joru+ezPFPSZGV9VtQ9pxqe
c6kG/9WCQCGAVvQqeCsvPBTNIekW70tV4ae+TfA0URIt7t/7rsrSQrZ5P91V2b9/7/z+eCxbAGh/7FGIdfFYLlpcVV16X6F2FVV5deLxeKOypKvUtcToTGlJ
jK5U8VQ0kSrJlaSTqUQyv6F5YsTjTTIjHi+JFjj2J+UVVaUF2uWixb3L+1aXVhZCbaHjf17a797Syqo+5XkL44lEtLhfab/GpenO8t+XNqxI1Xqhhc1aoiY1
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
EfD/AQ==
"# 15211
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax842588».«Determinization».«exists_deterministic_equivalent»

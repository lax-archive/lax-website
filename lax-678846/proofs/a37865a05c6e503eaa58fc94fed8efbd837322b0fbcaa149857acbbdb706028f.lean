-- Lax complete proof
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax678846.ExistentialSecondOrder.satisfiesInvariant  ←  Lax678846Proofs.Isomorphism.satisfiesInvariant

import Lean
import Init.Core
import Init.GetElem
import Init.Prelude
import Init.PropLemmas
import Init.SimpLemmas
import Init.Data.Function
import Init.Data.NeZero
import Init.Data.Fin.Basic
import Init.Data.Fin.Lemmas
import Init.Data.Nat.Basic
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Logic.Equiv.Defs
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
hXp5YFTV2ff9nXNm+d2ZuTOTZDIBQSFYbe2omUkmi0srVq1Wqrbat61UaYSgqRAwBKt9tR/7LsgiiCAgKgjIJrKKouICIiAiyiaLIouyiCKbVD+fGwkzmO9r
/riZc85znvNs59nunVbctm3bwm6FiaJEYZvKByrKKtLFZYV3JNy5ZKLw5toOVbVVHW6tq+3evq57bVW302upROH/dGlfeVf3TpW1D56eFCTV3eoyhjdVZo7a
VD5QWlZeXlJ6eq40UXhddU11XdVPDyhr7IBUovDWBzvf1aVTBtK1vTMG11XXnB6VJAo7VdXcXXdPBsbszaWJwmsfqO5WV1VTV13Z6daq9l1qOrgMNwigRDDW
dqvLmpUz+2QMKhvAyxKF7a5qGJUnCttV19RV1dZUNhyZrEgUtrvnwbvdcU1hIlWUKDq9lE4U1tV2P0NvUaKwc2HGYtV93SszGX8g4/eDmYC1VZ0q66q71GSs
ZxJfWXt3twwh3V1Vl7n5/sra6sq7OlVlztVU3Z3JfL/MtfZdav6RuTggi2QRb7cLM9avb92hw+lhcVmi8J6McVGisLqmW931P51q3aFDtiXd3DFjXJJMFHbp
mA0gu1ygjGlR561VNXVVNe0b2CspSRR2vjdj4z+r62qqunU7Y4iihsq62uoGcad+ei0asJWfha1b9b+qMtXwU81c3eWMQYqFno2yLFF4gxhR19qqurP31mSe
e9ZR3ao6dcxUxV1Vnbr8M2O9eyZ/Xeqq78/cnGURtVXtM5Zu+VNNdV2WNbSrzjTZW26p7dIhyyAy1l1Caqva39xAeWlZovDuLpk3uF0yY9TAQmk6U7KlxYnC
7hl0CP9ny9Y1zspuVd1uzhTZ2Tfs7Et1tvkXnW39Z9n7WRbuGv39ZzCWJ13raX9PFlfdz4yKizN9RnlJI06yPP3/9VM1hYny0kRJUao8WZpOVaRO7yqr9zS/
qWsw3PLybOdTXpFIlZyhKpvGs9R8T7tU1qg4a1SSNUpnjUozjaF/1lJZ5ijj97X3ZXqMM6NUlrCSRcWNSCtZVPLfxJUsSv9UXsmi0p8ILFlUli2xZFF5Ilmc
blguyqIn2ViISyaT/5WeZKoRepLFP6VHPFgWPcl0Ipk+w0IyUVjT4fR9bVgv/nG9IpV9a1z4bg927pwh7ar72nXp2O6eqvuyWS49rYF0FsepRjWQ+u8aSDWm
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
"# 17553
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax678846».«ExistentialSecondOrder».«satisfiesInvariant»

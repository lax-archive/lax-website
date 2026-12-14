-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax391470.IntegralStartTimes.realSchedulable_iff  ←  Lax391470Proofs.IntegralStartTimes.realSchedulable_iff

import Lean
import Init.Core
import Init.Prelude
import Init.Data.Cast
import Mathlib.Order.Lattice
import Init.Data.Int.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Algebra.Order.Floor.Defs
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Algebra.Order.Monoid.Defs
import Mathlib.Algebra.Order.Ring.Cast
import Mathlib.Data.Int.Cast.Basic
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.Order.Archimedean.Real.Basic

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
fVd5eJTVuT+/s3zfvN/MZANNwoDgICL6AZnJQoIKRsoSZasoVkNuOpCBDCYTnBm8ap8+FUGrAlK0oGKlgGwConCRYkVZ3EBEFAFZ2j6SK4tUEYQLIlVvzyST
fEmw+ePLOe95l9+7njNP55aXl/vjfjvP9g8N3Z9fEijok+evsJO0gO0fNa46XDW5JhKdkCIGbX9ZNJ4IRceFU6R82197T2qTZ/sn1o2NO7bDQwnHLuZYh1Lr
YttfeVNqU2L7KyPRRDgWDdU0Qcmz/ZXVDzSgiPrtQMDOa9YzKBJ1aC2LOu1VOdaTHIhbgYyHa8Y7Tqsca6dUzLG+LRyqGRQOxSNja8JO8461E4hmd2xLo05k
Ecd66MCmWBfb/mbdwULbH4nGE83ngQLbPy4UT7TmKIsmBjjIebZ/SGlVs0v5tr/asc9rEHKypBQ5SEWXNjU81NrURGfqnYEZ0Tp4jcUVahm/gfdH4om4g7WR
zVlurcOuA9EQGkfyU8S2rjaCdvA2m3GiCSSLKTwhFqoZlQjFErdHasNNyAp1Mbf0ojIyfryzEpp3hUFtORGrayrgvKYCLixw9N7IWF3d+GYbhT+LIOq3C4vs
4rySYF5xUVFRSqBPQ58MSNzfpKO4ZesUltiBFHtBfjKr4fgIZwPd71hXN+U/39mjRT+Pueg/Yi5qi7moLeaiVpiLSuxAn1TlFV0Kc3XovlDE2V/V8fAkx/ae
8APOGru3RQuFmyVTdX2bc+QV2v6aSDQcio2IVYVjrVkH1dTVxZz8uvGrI00B6VNo+2snOedeaVXVsLpoXaTqzkiiekS0qd6Kg7Y/Ude2pUqrqgbH6iZPas1e
oNl/TpkeOQ5QxUWNzJfSpPvC2STj6qITYqWxCS2iFIonKqMtsWnXYuHxzrhXhhybX0TiiVhkbNNkz2/E0KofG9lGjB8Vro3E2oBuQ0363WrIpRJZGaqq0tfH
gEvNxXgygeEqZ2B0DzS3ZmOBtSDk2f6RsXCdM/eBvGSqmkex5gnFEpFQzYiWfEmsrcXzbL92qiaUSETGhcui45v5kx5fSlXyhk7yNzMXp8LTVlNjaIemDtoG
qrYu2sLnmvD4RMuabSPSOq5Ftj8WmVDtrNXqSNMFUBBo06maFInWtNzGHKOpIBhs7vmCYL6jJlsldNKlY1RaVTWgrrb2UlUeCBb85x4YXhctjcfrxjnLIxBM
Nc7PqXUIapaWwskMXUpvnu1vw52f5+RufaydHteKpvMUf6C2tk2jOi6x/ALbXxmP1E6qDDgvp1QvNM2PZoGUx0PD4xPDnFXS/CzQ4FqKpQ5b13qb5mtjMMVx
dzhWN3TgiGh4QE0o3uIFGdZHzT4Gbf+46lBMEyvrWiQiOYtbz4tAQeNLYECjUGuBFkkoSHp/SUU62olYKOrElhyVgyZHu7dJQah5zgX0Y6EpBxV2ebn/wSYd
DfuI3y6vsPPs8vL85LdA33j6zy73V/ntQB99HCi2g03vZk0t0dRgoR3s46AG85LUEjs/4KQGGnn1+6+ZGtTU/GI7ECjRz1u7of+q/HZB8iQQzGuoYn2Unzoq
aDgqaSjZJmUFhUl6vsZelBQJNGkradJWnN9wlNSW8NuFSWCBkoAdCAYLKyoqAG4w7mWMWeBpTHo4GEMapAeSMZ6pF27GBZMZHEymG2DStMCkygCTWSqTuQTL
EFkmGM9k1K6TFmjHZJYHzCV4tshKA5Me5WMyK0OThE9kZekFOoms9mA8l0mPBwxM5mgL2bkA78B8V/YG7wRGxK/Q0DqDkZd30cvLGPWggAeZKC6w0AHcLxhj
lEsdyMe7glEnfhWz4AV5eDcw6sqv1mLtGfWnwVrsGvB2jAbSsGvghR/Sdx1YEcqGVoBfAzAxDCF4QKOpnPdg6aO7g8muoLuvhhc3IztkoR0CIjPcC27cAspI
h/S0B5PdO4JJ361g10DkjAIT2RMBmX3P7YxfB9Cd/HJGk+lBkVMO5oXIjmtvE1M04+SJjNuMpkDmIMRk9gNA+GHwXszSMG6vRfljoMdBT+Du6eC9maXxVdz1
B/A8zTLci1zQrTmQvgTY79C+f+YNFq4EXT8MHW7M7muhO6hMJ3WYxnmHxjkNYDkQOddp+y8CuKkn78loFWgNRE6gAeIKgPECxq9l9Be4wQOM/go3ZPZafVDI
yCTFbwSk53ksArMwaiPoHYgcCeZB7tvI3gLRj+sN7QAfDLYUUfoILwGrgd34BBb+ArwA8du9mAe4sR6YiwfpIF4DPMiC9D0KMB/2YQpOAEwdAL4GngWoHnQM
s3EYGoyxGqAjWAN4sRN4Dl/BwnxgI0TmKbyuVe9FY7La6SB00EFYDLCr8SSWgy5ixMIGrF7QVP49OjzJtRxN5fQY7/0w/xRg5i6AHuW7tZWTQJ+Z3MIm4O8Q
mbP5QW3kXAsjxdrIDWD8VoBe4HwoGD3M+TBdj8P1ZwSz8AmW82+BwSv4N1pDGrKRYS4HlsDUVSx9I8E6z+VkzeZGts7CL/+thfNRYDSf8zvAaAHnd4LRIk5d
PEjHdA7qeDU64HLwX4EVruDUjpQH/C4O0BpOr3LqQB66wrueU2fKpN78bjB6g1MuBb3IQi46g5cD9DanPh4MGj4CQ0Z/rv28XSPqi/e5HIuRuAtkpiHPRSIf
PSuJ7vqOj8WzOMPH4CzAXFs46Dt+VkcrE2LMFxzsMtAjIhedMDo71pm6uFHmIzEUQ2YK+obz/wKjM5xXgtH/cf5rMDrPabL26SjHlxw0HTwERj9xqvgXBxWn
YRrQEXT9LCwVdLUYs1ToYuNjwWiGoCeSXfMY+DjdJgtAZVnohSAq1gka5kZfqJFTMBoQvs90QVcB7/JPYeFZvg60WTTW8Zd4WyzRTJuRVB5mC8WboO3iQ44t
YjP2CvwTO8UrmkWA0cciHesFdnDxMfaI7RxuHOCYI3aCDgg3MiGT5q7AHhE6LvC0AP1dUL1gdFDgpMC9R8W2lK56Uc+xWrjoiDjM4cFpjoyvhIX5Av/kIvOU
+FKrv8BB6brqcnTV9dZVdx56EPXvSd34BB0xwSNgNEXye8BoquS1YPSI5NHkpMxAO8wWOC4GntIlSMN4HRidFfQt6DToFIjoDj6JfSc89Cs3joq768UtFn4U
uCiGWEjHPrFYWrre7gWbIleClsingBkc3bGDvyRnaZCZsF0k3VgFIk9gvVzHX5XP6QMxZoMESwOP6ZKW9CdOz3Oax+kpUG6GHm3vSjWysAswEi/xHr/ASt7D
Qr+eZPM4owLqRT292CG6/QMfy+0CbtyGOfIQaK/cCmzk8KIf0pWF/VDkOiiupfsqQUekGPNF0mzvdD3R18l+r8ocC7s4JuIDmb1bI7sd3YSFk3DRla/JOaBv
5R6Jv3EMhxhzUYKl4yF1UVpoD3pYXQk1siQIDILwTRFgTwF8Mtstb/tIzoeFExJPiMeVjtYBKfbKF2DhtARVpGGrdJFg1iyFFxU243n1A29M/zb5jMT/Shft
kHMlPFgqkTFfWfhUYoEUmYvUfAk3Vstk+kW/HLCu+ES8rGitcoPfxyidaCs/LKco/KC9+5PQ83YbX6/+rAO1FgZJ2qqO4ws5U4G5H1eg43KGghcrBd4DTuOc
XK1ZXwXWCO92ifek24Keg6507OJeUmXfyzcEXgbEmINKj89p8idpIQt0WKmRXbsAhRD9R4P1Bf9vRqV0/Vplr1alFnYKHAd2iT4W6qGoL32rNqruRfPV6wpu
7Bc4A1CPQ8AZ2euUdFm4AFDvNFzgFqn4QnlE4DNtdpqhza6Wa1XS7HRDjezUAegJ0f9BsCBEYjUHE93f1V/fTAn2R2Afh7rlsDjIAVF2QYCJIa9LsBckxKC9
EkzkHJBg+yXEDUck2FGJpWqecUzignzOoIVG43A4IxcY5+V8I3XNLTdWqkOSDshZBharQ3Kh2i8trFGgfTIN0qdD9I3EKvWhfEltlxZeV6Bt8ojCWvWBfEW9
Ly1sSnF7NATZ/XP99Z1Q+sZ+QZ1UtMV4Vh1Tqdtqu7FVbZGb1FvSwi4FelNeVNimNkk6LvYo0AfS+++rf2dS1bdJVef013NWvm6wJQIn1ClJh1IObTDWS+HT
1e3GX43zkuqNNw1sNbDJWCSE77AEo2OGBzsN/I8haLP8wMAKY6qik8Z2Ax5kQPqeVGDrBJYZywWdNuiccVaeN3YbEL55uqrPGO8Y2Gz8ICz8zUDaRcPCywZ2
GIKe4fUGyK3xZmq4U5WGu0SBdcaHoit13CG78QfBZhs96bh0Y544Yzwnzhr8N8k30XkD/Ldg9L3BfwdG/zL4FIDRjwafqv8/ZPJpaBp4syQeNkEDc+Geoiz4
wR8BQDNMktSZ/14LPGVSOnXmj+v1XJM/oYX59OR3hv5mgs9M7mZpjoUm/Sj5bL1cbNLLkgL8ab1ZbtJSRUsULVZpaIdsUA0tUz3QC1vEzTuMlYpeVJ8ZoGov
6PdGBu7AnZinau40l5kPgdapt0xQzIt+nNL4HzXEd00yPpbt3zdBv/GALudzoG/2XSZ9ZFIGuaTnU/MTk61UoMvISx+aHfabft0c9XK76qYH/GVr1AZFivwV
9Sa56E1Fy5W+pPkzGvCXJr2vqF7RQZWGzuimr04bQ2+kxXCjGNfjY/EoqJTeNzwYhCEQvg0G2PPAXHOxoj+rRSborFgk8Lx5TtAuscwErVJe7DFNEtNc70jh
e0+X0T7znIkdcr95xoQbs1xIX+my8LmJH01Bq8QcF8jjheiXCdYRx8wNLnrT5cbTwkOun1TaJuMr8w0TG8zLLWwzQX/Q4/5Fl/m0C9RxhQvLXHOlnrYrwclK
yDdU2loXyOUBZdzrIVWXTi5a61pg9O6ISdimOnbWgcl4xjBJUceoSe65xvVW8ulScx1d60ZHdAF1uwqvoDe9Jd3ohQDogqsUAyD6l4MNxgJxKw1+yxhywfxA
0hz1iAt080/ALlcJ/SCOukA3eXEUnFyvQJ5Tnq9d0D9IKG0V3KRWII1c9LXrkLFK+bASmGqsVlckMe1OYvK9BJPcnxgbVAOqZTgtaaNqBFZ1FU6gJ0Ubca2j
G9Efor+uxgEQibeTA/A1Uw/Az0ywZcARDlF2TNOHzBRgP3GIBxboOZizWIC9KCDuf8IF9qqAyN5IYP8P
"# 6848
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax391470».«IntegralStartTimes».«realSchedulable_iff»

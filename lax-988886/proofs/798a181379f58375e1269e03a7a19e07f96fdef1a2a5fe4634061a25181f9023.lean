-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax988886.ExistentialSecondOrder.satisfiesInvariant  ←  Lax988886Proofs.Isomorphism.satisfiesInvariant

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
hXp5fFTV2f/9nnNm+d6ZuTOTZDIBQSFYbe2omcnu0opVq5WqrfZtK1UaIWheIWAIVlvtj30XZBFkR1AQUBaRHUXFBURARJRNFkUWZRFll+rP50bCTOTzNn/c
zDnnOc95tvNs904vbN26dX6X/ERBIr9VxSOlxcmy0vL8exLuXDKRf3tNu8qaynZ31tZ0bVvbtaayy9m1VCL/fzq1rbiva4eKmkfPTgqSqi61acPbKtJHrSoe
KS8rKysrOTtXksi/qaq6qrbypweUnu+AVCL/zkc73tepQxrSdT3TBjdVVZ8dFSXyO1RW31/7QBrGzM0lifwbH6nqUltZXVtV0eHOyradqtu5DNcLoEgw1nSp
zZiVM3ulDSrqwUsT+W2uqx+VJfLbVFXXVtZUV9QfmSxP5Ld54NH73XF1fiJVkCg4u1ScyK+t6XqO3oJEfsf8tMXKh7pWpDP+SNrvR9MBayo7VNRWdapOW08n
vqLm/i5pQrq/sjZ988MVNVUV93WoTJ+rrrw/nfk+6WttO1X/b/pivwySRbxdLk1bv7llu3Znh4WlifwH0sYFifyq6i61N/90qmW7dpmWdHv7tHFRMpHfqX0m
gOxygdKmRZ13VlbXVla3rWevqCiR3/HBtI3/qKqtruzS5Zwhihoqamuq6sWd+um1qMdW1gBbl6p/Vqar4aeaub7TOYMUC22IsjSRf4sYUeeaytqGe6vTz21w
VJfKDu3TVXFfZYdO/0hb75rOX6faqofTN2dYRE1l27SlO/5UXVWbYQ1tqtJN9o47ajq1yzCItHWXkJrKtrfXU15Smsi/v1P6DW6TTBvVs1BSnC7ZksJEftc0
OoT/hrJ1jbOiS2WX29NF1vCGNbxUDc2/oKH1N7D3BhbuGv3D5zCWJV3raftABlddz40KC9N9RlnReZxkWfH/6aeq8xNlJYmiglRZsqQ4VZ46u6u0ztP8prbe
cMvKMp1PWXkiVXSOqkwa26T9bqDyB9qkMkaFGaOijFFxxqgk3TD6ZiyVpo/Sft/4ULr3ODdKZQguWXA+ySUL/qvokgXnkV2y4KfCSxY0kF6yoDyRLCyuX05m
0JNMno+eZOq/0pMsPA894rka0iOmlkFPsiSRLD7HQiqRX93u7N2tXy/8cb28wQ1y4bs82rFjmrQrH2rTqX2bByofymS55KwGijM4Tp1XA6n/roHU+TSQOo8G
Ug01kBJySs+SU5JBTuF5FVD43xVQeD4FFJ5HAYUNFVBYkkgWlmWIuzhjVJIhx/KzhJdlEF50XsKL/jvhRecjvOg8hBc1JLyoJJEsOpuHpMozySk7Lznl/5Wc
4oLzkFOc/Ck5xakG5BQXihQyJJcp1fJ0ORalMtgozMBSlL6vJANnSSoDy1lNlcmgJAMwE0lxxrbS9G1lZ5165s0oOa8IS/67CEvPJ8LS84iwtKEIS4X58gy6
SzNGZelcFBekcVGcIaXSgoxRMt1d1FS2P5fYFhRmTkjka9M+zZu0TPv9x/SIm3GdSwvPrdxV0zU9Dt/UtbptRoAvK5dw3LHz2QkxpNrMPbd1Sg9cLavTMxNX
+PVpnjjstp2qz2XGRefJBd1sMSMZdHPKitqqLu2rKjNwVXao6liQlsTdUdOpc2VN7aNpU7d06dSxU03nB6q6pHvd6+sjnISUjGyy8qGuVQ9XdEjPX90I2bXq
4bRx55rKLpU1D2dksDfc1LW6VdWDledwlwq757J88d6/r6h9oEPVfedgyhP5N1TU1tc3qWSdFjIQCa/XV3Spqo8zqWQqkSouS5UVJcuS9T4uWfgTq02djWrn
dhYnkskGjGUeVprIr+30E16K6/L9n8BnyviWaje5q063iD9k2Ep1ZcfOtenV7C3t22do4zwKcOfPJ/L6G39HTadO7c8VzhKnzqP5lES8quqHK2u6nMPthobO
sj8jN8tkvUHUrqq3cfeSnrseBYn831bW3tih8tyZhXX1X/qcFIjpbFSls3TXuZ1lifwODQuuVnelV2V1cz8eeVtFbavaVhn1uFhOWqosw6ourdJxtu1UfX9N
y5r09Lt91+rKR2oz+K/o3LnDo21ECm3cnxkSra2pqO7SuVNNbcZsx4rObdIve0Ei/8F0Oty64fyZTQNtSkBrqE0x5eJUoqi8tKykpCxZH1iLz3MHihvegeLi
RHHxObJq2mcK6GxZ20Dyt1XeXVnT6bYKt3g+ZyvF6at3dm3bNv2YkmQa4i5nF8+KSKqYNj+RXmae3UAWJUXnl0VJcaKwNJkqKkqVlRTXA5f8VBglpQ2EUVKW
KE7WU1V4ThxnF88mf24suKX6fyvbpleyKYmLlQ+1qUq/xq5M0gF/xFWSkTp37JzeMmlTkQ6ZTKUFqU7t21Q+1CY97Lj7Xck1NOWbulan90LuyyDqnAFnmrFo
uH37NvX1fD0RpWkA6RVTdafaNu5xGeD1absLfq6HUzfslzasqG53nv1F5el6qKqurelUH7jLE+eSx//DPsqLz28f5SXnsY/ynxYAqfIGBUCqXPKVehuQs39a
8T9QL2YX4BzlZ3nJ8JCdM3CXpQntgYoGu2rOjUsT+V3OJgF1l6Z9Rr/wgfSE54H6YC0BsH5fZnj6US7FZQVlRcnS+qtaeJ44WtgwjhZKHC2rJy6VJpV7Eq1b
5/+znhj53zk/UZdQd5SO79lLUPjjUllh3Z52+YnCROt7EgWJwrMdz3b5ibK6qaK0qXKZKk5IpVs/lyz8cbJ+b1W+zKQSrVsLraWJ1q1TqURKpJ0qSrg1VKo0
4Razhcm6m1mYSpQImYVFiVJJyAtLEuWl98hfPbpkonXroqJEeZn8l1Si4DzrZYli+VeeSCbLzy63y08UnyVRyup6wouL3H0liWQqnZ/iEnc6VVxXk56bL0u0
FlkmC8sSqVQybaXkx5VUUXGiqDhdhCWldStFxeWJotL0lVKXpKKyVKKoLJ2o0qK6HcWlyURJcTpdZalE67LCexKlqVLpGaSrJVnmYksmS8UXFKVTXZZ0VwpL
iqQoTUqzOJEsPruvvI7XwnJ3tTQdZXmpu1RUUCSPzKWyuqVkSkqysjqcJT+upgoKZLVcvEpRQaZJFIopFCRlpe5noZQnRWmaSqXc3cnigjKpHVN1uOsX6zRW
XCj7CuvZrJWl4rql4mIpxQvqp8vrpsvFEMvqaUzVcVBankwky8Rwa/LrLocsFtVxXpYqTCTLikvdxeKzCIvqdpYXFEtyWHZ2usRVQKqgLJlIlRcW/ThdWOAe
nyovKk0UJpNnkRQmU640JPcolJrznnsAZWApj2VDacvY8FgqYKkgLHoty0YI2vbDUrSU3zKxUNgyEQXL2BqWCluWsmHBBh0TzwVMJAAYOwg0zbrQZ5kcWNpd
bOyFZRr5YZl4voDFBSwPUCGLMXUhLP6cQba4EgUXmJjgb4qwZZpQNhTIhp/JhkuA3GY5LXjFVTAxBASqkWWaCO74VQJ1pUAVAMXNeDkTpvkvZaWlrJTISilg
Wnh+ZpnmBbJwkyxcLQvXAOoSbVkWf8db2UpdCou3qZ+7/PNWdRks3uWFDfVLizqACG6HaY6mlonfIzj+KDjulMdd91l/vY2tvVYecpXsVgmLfzFXaljmijYi
t78D/3u3KrJMrAyWaSJiLLBYYQoFJFUrIF0A0+Q3PkuX/kPk1wFWpMaU45+WsR8F/AVWV11uZOUxWFDm2gdhmVh3wGr1L2hzrYgv1huAucYj1P1LCHsMUL+C
YSdWW57eALuwH/S1CFk6NhSwwlC/htbxEQAC0I0f05Zu9G9YOv40gCAedyzvY+BITIbIvoulm8reJj4BmQwgC33RH73RiBMx04V5TGByLS360fGZAKJQLZXS
l40HxyEAzoC+7kpYuvnFAvGyCzELF/CXfE4gtbZ8nARORB44Ew5Cs9EEXIog9PUtYenrroelWziCoUwwrATQBDd07oElYJdbBPQycBX0dbcJjF9gNgDIBt8A
10Ff+ydYOrYJgL7mL4COrJWf9joA6iooXs8/8k1wDbgF5iYUWubau0S6uwHrfXwIbsD1yPkb1/4Iw81wYG60YZlrOwrgV64aOosa9shPey9cRWhWcStu/gq1
n4Nf40+4tCUr+BC/BE/Cgb7WFsJ6KFgxqN8qpb/Gd1C5FjvwMfZQIYTBR3uoPooedTO0a6dax4croBF6oJdSeZblt8E27K/YT/EpFUE+OAi/McwKgDm68QAF
SzcaJM/4VAVcgIHqCfRXnThFzVaiwW7KUhdYjLMrJypOUJypLkEZOBl/Nfz5Dwq8TDcV6TfJFhzLFHAh1EVyl/uAcxRnKy5TpbgFnIf/NSwPgFfrpi9Atrwk
z/gal2DVzGI5R4GvK76mfou/4pYV6iWgF1pyIrgcfFdxlXJ+MKAeCHKzCoBblb6urWi1o+D5XAHNsEO96CriI7UIaxQ3qXcAi2MA/oULwA8Vd6gwKjcrlW9Z
tg0GuF3xE8UvVATdgaxdagvwAmzm8EHuU9yrHGwELjiuPgOck+6NjqO/+loxW/1Wac0AffxecZAW4qj19WLK110tdlkg1E1x2RyrgV/hEFaojWqg5ttqnALH
6P8As2A4XgegLrb4JHgIfFpzlJ4AzAHGqF3gWD1A4d7d4AQdQBgfw+YsHQDnaH2dyL15EzlhiQYuBWdqztD6xi1y6rWviGpjr2mx7teUmPcC+W0v1IC5cSe2
i5mucN3F2zJ1zdtKDHWZ/LZf0YC6AYrLFedqztF8RXOZ5irtb2lB33jIPWK9e8SH7hEfuke86x6xWnaXWXUbdmiY2FTxbzEcVpZpckTOLN/jxpHtWlwatmhd
vl+Q2bs0rHX6E70XmxVXa+7UQZj4fiGq8ft6jcSRDwRX/IAG3tfz1Fr9MbhPH5VT8Ja2XlO79Fr0AT8Bd2t+pvmVdmCaSvRpEpKd32rgIL7U7/zgszgUPKR5
UPO0C5UlUHGB6m2A7/Ro8CuwuzmN43oFRoATwFOafUwIprlP4J40QH8zFnwOHGSswBMG4rV6mRnoa6zgiwB9HGg4wHCUCcO0kKjW3JGtkw0QW6UXYKjpiyCz
OMLwmXOYZxrgHTyl+I0ydwjPtwv5tzWDZX6fgGUKS2GZVr+FZW69VXQ5z5XxAiO6FFWbyAvy237RuE5H8VK+Db6PQXqh0fHlRlz972cZLjW68XSJKI1myjP+
lgEczDBXWKHpBlxh1hmR7SRjtV1i+I7RTbVcYQrsegPkYIH59cvmaq41W1zImcYaoNYb3VQ0WhcjthqJERvNDfwdN5m71hhuMfo6zNOWbu4eutuI+99uLuRt
3Gj+ssnwY/PLtYabzRb9geF6w+1GXy+g1wnCFuIhm0uCET9qgDw0G2ce3AQeEazD67F+ayC+co/im1rfcRcsffu9sPRtD8HSv38cli7sJ4bc6ml53jrONepe
sjPW1yNG3deIUf9HnvZ3BoDH3H1CMqZ7rDk4Yvp4YP6mYT3lOWpGek6Y3nqzFvPob9jTwyc9vT0wjUWXjQhroqebMTEx/uOqh+FAD5/2jDMwTT1ic6cVrGme
/drETilYh9UixSGuXT7l4WTPKIETRE16aVjPeUZqHtUcYfarFYpjNE9qvuB5xsC08MJaiDP6RUzSq9Wz4ArFNYrPezjfM0vDtBUkYoInzHTNfWYR8JyaDa4V
f8nlnkW6DscSPcSYdnJF7wvCMhVyJf7eHJZpI5Z3bzEs0/o6WObuYUL9NTeJvW5w842V8rRXeQD1O3i4AvxUqfYAt3j4DrjKo+4HLOdjD/g0uFJC10EV3OCx
wQ2ej7ABplKOrQyJQQ4UjcS+9MBqAnbTfNk0PaW436MeVh7waw93oMlBT2Oc1HmcDR7xBGEqkW3p6m89Yk8TsB+/AIdp6p5mMbgfPIwgmlwcPwgbJ9Ddq+/+
OawA1CPWNC1JydNaPQrwSo7VDKp/AizkRM0In/Q6yIb+Ry6sS8H+Xo706q5XwNLVE73AVbi9n+JQb/lWWFnjvbCiNqyIjT+Bvw+N9dqYZGySE72c4OVMrwMr
HIOplBvbHwJvemCiZEr/WuwFLsJy7zd4zXvvfG+cuQw8CJ4C9XzTlE0Y5TwvX/M6+HuzFvlc4uVibxBXvOPVd18inHAvWNvqMj5M3no5H2WQH3hDiEIPhFyX
/mgOS/dAC1iXgyu83OLlei/f9+oBuN5dX+11Ada41Oz1Andglbcl13gPe+Vyf+C1Srd4i/GuuYU3c7uXH3t5wOvgllE/am4MArD0IJz0Avdii/cmfuHt5pOt
La3j3v/hrZyMFwDuV9Q7zN/4Bz4PfuFld5+DZ3Briz/ziJenvUG07efTd/9BeHrWnPCymy8ArlFD8GeuUwwMxt38QNHhUz6XvXHIhaXHCGMFYG8fx/k41KfH
oifc+S3ijIZjp3KJe94H3IKyJ3yzXcqG+awTpi8kcRnn41M+zvC1Ekv6lWUmQhLH8ZjvA8YCo3ybwWm+V9xt/7Z6e4aD/cAd4DM+LvLdiAuekHXO8V0PFu8y
M318WQjvrq/2lfv5li8gRdUzCMPSE4XkFuB8H9/z8XWfnoR5cOe/FyonQC67Ho9NPqAMX+F1vcE3DfwO/Mh3/2pfJUZ7FoEvgut83OYLYYgar+t0MAXiHydj
nw+II3eyHqnATZp6mmcJOFTxec0vfCEMUF0uGKn4qS+AZ9RXPn33IyLuld69Phv8TB/H4/xc0z6GbhJjGeKZOmE/59rSFExV7m046WNPP0/69LOYo9yFWdo9
f7BfMp/R6O9/1nMQPAD28LO7n4P9RyDy/fSHwmiWFAyWmQYJKFMxxg90U5jtOQ4eA78AB/k52r8XyDsNDvNzqH83wI/BPZrvqk/g2Qovn/W7cp0DcRuzMFvE
OA03wboQfMrPF/yc4udkv56NEcqFWKddiM3aPXSxHyjE/bt8EzwjlOTMM/1c5K8SEv9mmZcgIWcuVviBGpzxvWB40HdYYYYAf6nYw/BN//3IO6y41N9O0s3N
Xi4293hae7m2jrCXEYSlX0KWS9G7fm70812/noce2p3fr90TdvqBK6HmA+Bnfp7wBKEWANhsTouDnO0LQbebIrD3vSjPikXy/Psb8myzRp73fiTP1pJG6bvn
ieles1e7YdIvoWy/PO0v/IAqtvi5X5VY3Ouf6fnCz2P+APb5T/jVVQCP+rjH/5LnSy/3+foRJvalHxYsswQivuZD3aDen+JjedLP3nzFs8HHHv7hArvb70JK
iX6TuLbmMQkPIwiYxciDZRbhQlgmMlBm7EEE1B8B7vSxm5/f+1/xduOlfX383Pe+Z5CHL3unCtL+rEN6oaWbj/e4VQuBCPgEOZlmKXCxpe92YOWB4zjHN8rH
Yz4+xSjUMlh6qUv436YZWBH8epWXk3z7PBM9XOF9VbA/8yP2Eks3n+Fif7UO+8v+eb4PvZzp40I/55Kv0sEJz3ov5/rWEKc0uMe3kItpQy91PUXjV9xUarmB
dTE+4tt+E/vMA2ufZ6Wfb5DreBH6mi/86haLu71808fVVK9CA3iV+7xcy91EEHzHsDHfIT9gFuJQy2G5J0jK3zRP0qrvPXKAia3wNbHWm8/8/IT8gldhA/v4
+BlPEc3BbYZXchu5l0O9SIAxvdQ1xKZRQbHJJ3F1sW8veYbtoF6D5W9pfU8eZ0AOEzm06AgrC3vMEU7yTfLxhI89yf+QA+y7oV53Nzg8yQD8LfGkLcUBzzAo
u+U6t40Iim6AdQE+Yg+b7/B1H3r4+tocZ/cC1BsAPvIu9vGg/wUbQfhbWqNstULsfyh3cxi5kfNs6BgGwwqBM22OtLOgoyGpjX8USIu460an2XqJ60v0TXPk
2Xy5W329agN6Md6QwSKslH+R+TJnL7CBDzHV3oBp9jHvDJvL7QBOel8kF9lrbZjYEk+dVbz9Q8GyGF7XcgNi0Eukxo+/b0vC85Y87bdtQP0G4GJyFY/71tnl
q7lNkCy365B8KCS5prXNdk1rhc03bLUQFt8mPyI/sLnedsAdwoeUdYvdWL0Il8jOjeLR418K4ZGdLvm7bGCwvdc25fjMtoy92wb8CesL+8f+0F4blnoTFj+1
edieYIPDbFMu9NuHXFActXW5VPD2ERvWEHXCnmgfsE1znHY5leTEPm4D8a9t/sceoTBcfWPbeBDqDxYP2hcdsnnKDoDP2+otWPzG5nd2EOwR4BMBKb7Bpb6A
yD4KqxF08wtcbprKgU9KpzB20ShlaXuYkPQupqlnAnJsvhz7VABQa6CAaYGmNqYHpisbAwIDAv0CTwQ4OTArgK2+iTaHBuYGYGIG1nZMsTk8wAmBp+yJgYUB
7ADozx4dWBpAAOp994o1C9EEwMi/pwRWBKA3ifkEoba4i/QzTkdtlVPZmNGgOLclgSbg24Gf4XvgF/MDfDXA1YEgTPQSycavgKVWweKyAJcGuDJg1sqlMe+h
2GVpt1TUi9BGDOQD4WglLG4OmE+Arcoy9kcB4Kj6IKC2A4ivDHBDgDsDQagdsNjb5kTlsmbelXBuFuG4+LBP3NzB3h0AWuwMcEeABwJ3j/Y/6/80cFpYNeUe
d0t37R7+mBx+OAD4V8E6FtDlYkfvoo92lSF9Q20fDcBSO2HxuM19Ae4N8GjgBvwZ7B78O5YosNxE7xV+20vlfoGLflQd+mFuX6t30MWPgUFd3szFP64O/ygX
/wCpIWId/251qGCHbmjL6gfB9tsxLDAlKFqoEi084GMH/uP+aj4qjQ6111XD46zlpSE0BZ8P3o9dCv0xM2jDRJsKOYMlcdiD37gELa8jaIlL0ItB4OrAMOCA
AkNqFyzOC/C5IJ8Ncm6Qc4KMqX2AdUzNdFW3MDg/sCi4Nigi5hPgFS9jCFgwEeAwrNELAx+7hD4FoXQcfFK7lI/FGPBqofaaX3Ei2r8Z4IcBvh3kW8EQImgG
bgheiqc1frk2yM1BbgoGUQC1H7ASd3AuPsYfOU8cE/+kN+F/9mjLxivw8K9cgmVozWUQ3GwSBxtfhHw0hfoSbp+6V4h9QuwbUoelxdU/pL6S+MDeoSGh00Eb
+iCGSCJ0wP2XBXVEwIaHAuDpgPoa1ujQmYAN9guFoL75wdY8HBQKYkoIfdRQw9uOABxhZpgvAtNDwvYoI2wfgo9jDP98EOMM/yqkDcbf+IxZhBMBjgpyWpCj
Q8L4rNCckA3dqDGsf+JLDd2oqcdqjQBugDrqqnVDkMsMr6ePtok9ttBYYXBLkLfQYYU65oJcoRtdudxYNhaox/mGeUaB3YSW7nhfZscpD3uBq8xY1QdcbVxJ
/YKX6EbXibPh2pA67uJ5EtxomOSVutHN0ui+BJejCJ/7vguyA/uC+0IhDAI8lfMxS9q/0W1ug3KNXLU9kB6sfhdS++tFOCU9LvtACBir9oXMHvRVrun19Lim
951cd/tICFCrxe2GeDDEr0K7MM3mE2qg2hvi0RC/CbGbI2JSn8PioRC/DfF0iH0dB3oPxtcdONrjHjjCbaf1dYDT6nSIZ0JbdG9nqueMgJvFrofe43qc+FgH
MKXj5BkZKs/YieAgWiOdQc6g0BPOcw7WGImp/MAM1MPJD41Y+kiKdjmYlo0jysMx5FbzlRpHfuJKdKjaafgMOcoJojE4x2kOHRU33mRkyA1QP3OldKmEplcc
QJe+Ks/IPAeYqkc4nOaY2EjnK2O940wxJoavjXXUjyNG85jhAs7WJwwXcYwGTxu9Cd+ab0W5T2kPvzNczhG6m4ev01XuW04c881SR8dyXxV6udLhRsdBczH3
Jk94rAiy1zo2Bns+IId5uIGMcKcjVbtZgp/DMtEtdAUm74VO4aBIKX7IldthRxq/lzOLMQbUabktW5wXna0OJzhnHDzP7ZzrHApxstMtjOc94FZyN/foT8g9
XK/BnSLIXdwlhL2nPdxNHuRqvYc8XEf9104cB0xPZ0T4VFDHYm6lftxhz3AYHBK+xOXhGK0sxP7j2HjH866Hp8meNrM4JOyAY8M50N1UAlYZVHcx7I2eDZ4C
Dra5yTPUPGlzi+eMBofbehNG2CNsy8YJ7eEom7s8x/Vom595XELGhuMY5ZkY1rHfPC1AfCHMmWEHx5ybud1RPZTFVqqnsjgjzIOO6qUsfuq4O/c52cjFlUgh
Nd9WfZTFtx2+F/6t1De91ZvS8ADXh/VBjASsTtBLMFruUnS17VqJ2147he1hQMd3yLN0Zxj42vt2eIT5yOH7YX4SPurd7HC856D3vfCBMExslBfWfrMhxLkO
1zvc5XB9WJ2AxQUO7ZPejWEb3+pPQtwS5uYw94RD4J5wDqZ6d9rM6R4J2PjcxKnfN2Djzz37wv0i4kSaij9bY3xsxuB7Jp91DMYbgf0jF2GuwRUnw+we4eBI
UIznCjf/S7nGUxfZy90Lv0nuffO+EbmA4yNy9YbJ0x4ecTuuFgc43OcM9O13no/AxAZGpHc3LMi5IY6KcGSEQ8I3zA+RT/mGhW0sMGODYhMjw5wqfIyOZGOX
d0CE2cuEj0meXOqBHrDRYF+v8AqXjybCRz+Pjxcx2NfTPI2PNyMX4YDB5SPCfDnCVXV8XC6J5GopAOIfRoCrMcq3NLxVSFsegaUGK2uzZ3dIfNKqyA5nb4hH
QnwvEgQ3hv91LMTQc75NYRsHzVchvhfmtjDXRkLg2kg2nvZtiDD+jdD5sacx9RsesKnehAuvlZjm8bA57WWeFgy6BMbi4KlIUyTFRn4JSz+hekWlx/GR77Az
MAoT2yb0DFVi55qtvvZ4eNsnHtD/WmhlkKedkVHhPiglwVaPn2H+ZYsnyrsF+RRPzxD7hLk7zF6RkLySGuaiacJKekN4PjoyamOG+9RLpFukGw+TaqjRCHkO
UbOiQArDoyucrb4Z0QVCDPpGrXnesSE+E+Lo6LDwhBCfDXFclNOjfD7qgD0jH2NGiOXsAeZzQcTBfnWtNJMu4WvREPZ5kDsvzOURvvVDUjnUAyVNiO99C10z
eD3aN/RGdFMU3fzg7ZJYlAVXBnknP4xyVTSEHAzxS4ulmxfMbYIma8KyYo/yg938/bzghRGMDe7xM0DzkgcLTBYDk/1fRjnQP9yLo94XQ/wkxG3RDeE5Ie4M
cUeU26P8UugeGubuCA9GY9BPKeG/MdZ6vgzxUJjvRXggwhNRXh7GxfgFluFnNm4Rkbkd86bSRm9yn7TU1PAsoCNORr8Lz/QPyRqbJRI7ELXUKGXtDnd32Nfh
91EOyuLArIfAPRG2Yes3vHja86QzLWuo87QHHJkVxEiP4eisAOZkYXLWcaMbKVj9o9IS4Sp/HPlQT4seZ5PmI6+X0lTrRzXaVe4CciF5Af39PEtoxqilXOqG
iObM5jZv9qYoX+dgLMyanjXf4eKsdVk44QeXhThESffulawoehA54MUmtje6jtZ4D+jlL9idH+BgeIfwFJXLC34VvWCS4ma845usuBUv+cDnlN6EqUq86Ys+
D6crfooXfDMVd7sJ3BrvXvd96Hq4QbTFheBvuTI6z3OrbtSqqWVjp28f2Gy1D/wSs8KTQuwf6ZUtBi7ZXQirfH5+DV620ncUTAjG/d4reQrDfW86nBThiQg3
RiWhOOkrZXf1mQ+8qtn0yFgXxbXiIXb6fLyOA9QO3/UcpNwrmMWujaEbPQKrCHxEjXXF+HuOUryA/9aNurkfBVyHe9EOXMWueAzsKa1UNU5Z7IMABkOM4SVJ
V5q6rzmbTJPnSPVKNvASoCYqa5ianc2+WeymeAYhhGZFuSSLr2UHwWVRvQRvuG1OdcrtKb0pZc14tSZbXue8FV6WfdgXom2W4F33HeUbziPW51iRzVejh/Ur
YT7OdxR/x+VZDvra7zpy9d5T/BU3Zzvo7kf8eISrsrg923V8OYLhI+cBS01R1n7/IIdTwtyZxQ+y2T3az0wL8yG2PuUb4fA/EfaVCxISq8jC5+ZRtt3l/xcr
3/OD/54dWR3igGjvHBFtD1c77/r97A12WuXvCz7kyja3Mdgn50JcgV+OifLjLA7MCaLgRDafj/Ii2iGEpkTl9BE5QXCPl0Oz9BKUSsNUlf8giWfU7dLUuFOE
MlYaKJPUszlAG0yLvJc9M6df1MTQy1gDzCdZHJXDJ7N5Us/N2ZW12Ya8aDyppVU7MyeMDX5kf5vFsTmck+OKIQpLPaes8ZEJOT8ADNFgr2z+R/GUCiM0M4sL
s/lKThDqRTGG+bpyjYezcvhJlHfp2PueW623PeA7Obe+mmPLVwrR1zSsHCyIDopwWYRLc7gkZ78C38hiN/TCyhwby6PfOxLnNmTzrZzHwQNRTs/mhhwtL8Qu
AHfmyLcGqNkYOZSDAL7kmw4XO8/lvJzNkTkB8KNsbo6wT9Z6e0n2qRzv1Oj7DmdHzuRAS13sgEdzuCtH+kE50sraw//H+HqCPfBydJvDA5EBMdFUH1dT6+hn
f7D5Wg4EW4imDvsv4ZMYze0Ov49wQhafz5J7xN6xfKg5yhpj73X4apiHbQ7L4fSsxZ43wizjZNDhE9kO1gdO2LyW0zDE/jWn4zTB65Ojoy+5h94oN+8EfbyZ
L+E4f8eX68q5Fo2gYwMDRdaoAHgxJ8VCyBdTeTHKmdn0BvFSzG+jm/HrgxgdaGw9FwAXxjZ5KrgajHFuLIRCZOGQzqYeJb3LqYFLrQl+cH2QjWmzeLb28sLL
b2wKaWEwS52ExX9yN/huDv/A27k6JhF/XeQaa5EG4wzz4oX+Q+iBj6PHYjAH8TgsM1fRbbjl8bMYr5jgHyyfprCS+2LyDQQLxLqLUQ6eid2EWuhZ0rS29Bh1
zMCaDugX1CrAWgOswRy9GiNdtceG+Z6F1c8H9s9lt9wQdFQ62FG8heez+W0Oe+Uux8xsTlZcDd3IbdZyZO6rGK8WYGDWYu+BMMeBXWfY34Y5MItDszgnOwQu
zc6Cjs1HubUc4HO5m4IDovJaqTtGBmaI5+oekBclehNm4TeWjTO2h3PBAfjWniefxdSlTXHw2dwmaAYdfV3J+7ERmJtrYzjm5XJG7igpEbCbGAAf/z1HPovq
Bh8NX0Dt8lwuyHXbFi8ri84ERG28k5ttgxtzI1KhzFO/l0y4t4HVCvolNUHBqhAHus3jusAXXBf4mjyfVXtzgdUKXBvj9hh35+ol6Olzy62+PjeTHuBzi8TB
PrdIlF6Hbr5NXn/Fv86V8ksQaHtfLqDehsWtudyTy625wYMx7s/lzlxTadxcdmRd521swM1mpcw0zYdJr8Y+lguMDB6PcV/ucAdcF1ip0Cd4IDZOcPwnFhAh
9w4eibF7bgA8msv+8V7BDwK2dPscWLm4+GQuv8297EyM3+byiVxXlz9kfk/F5wY/i7Fn7iwHY53ecVtiwMLgoBi/iK3wga/lTgo+GeMhOWFCLp+Nv+RMyp0b
xzNB+exrsbS+4ljty+FzDnMG2dNzOTbOMfEgODUexfL4xlwTQ9g6EMX+kOYc5814MxszbDUsCM539CYscPIsG08EPVzskNNsW1wZc2N4I/iaY6MJ3gpm2XjS
bqQbNZYvAOmj1/2QqH/W5T/72OGVK4KbHSZnBcFtzorQ27l74mJWOxy57TODPn7q8KoZwd0OrxF76OZfn8tdudwQD6IJdgcPOjZ4IJ6P2w/FbVwCHonrg/gV
rMswwv9nnnL4B0Z4KH4vGB4XQOBP0kH+XQtrrQ12DzOXrWmzV14EyxHs+E0uv4vzoiBUX2XxTIydOTvOap7J5aC4LPXP42XZ4IC8xvAsVK1+BlRDL1BD4BrT
+B9i/BBAV7qfZO3Bq0HXqlYEXauaLQVa8yVS5tvj5VvNbbD4dN5yjM3j1DyOzdOLsDAsPsI0XyEfpthTBeoVBXwenJLHyXkBbA2qVeEX4jPwUh5nxbXbUubE
vG1BBF7Mkw4RYWWDS/OGGhHzfGVxSZwv5HFmHhflcUVeGKGleZyTp3bD4oo45+XxtTyuzpPPrfQeNBOnr5epw3WUHwu6Pcddkkg0P+BSvi4P+P8=
"# 17552
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax988886».«ExistentialSecondOrder».«satisfiesInvariant»

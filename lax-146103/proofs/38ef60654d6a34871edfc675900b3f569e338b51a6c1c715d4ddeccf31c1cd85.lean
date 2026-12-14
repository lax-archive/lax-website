-- Lax complete proof
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax146103.WordStructure.existsUnique_wordStructure  ←  Lax146103Proofs.existsUnique_wordStructure_proof

import Lean
import Init.Core
import Init.Prelude
import Init.Data.NeZero
import Init.Data.Zero
import Mathlib.Logic.ExistsUnique
import Mathlib.ModelTheory.Basic
import Init.Data.Fin.Basic
import Init.Data.Nat.Basic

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
fVd7eFXFtZ/fmpm9WfuckwcSioKCp1WJbOvZ+7zr9SpKvGIR1JT6QZqPBkhIKgTMQ1Fvby3WooICIsgbFEVEkaoIKvjkUxTpp1S06ndFRJEqiLU+rg/Ee+ck
52Tnwc0fyZ41M2t+67d+a81kTf+qqqpoc9SNudHWaLWb/x5RM91LpLxYPG/z3ejlU5smVrY0tU5oaW2qzdvjbfbLaifXtDRMbQy4qGyYNKUmMC58p9zouHPz
g7QbHdfQ2FLb1FgzOW/LuNFx9ddMyg0bo27WjXV4GVnTkl+WcKOTa1taapsCh4yqCyzw4m50atAQc6MNjc0tuUVdHQUCunpq08QRNY2TWmsm1Qa2XtDQ1Nwy
qmlix4FexjDVeaGXdaNTrghsm16g0AsG7vs9sRzviebGqOsnXN+LZT0/nfXza5NtNJ3f0nFCqjNzftr1AtxVTJnWck0gzuHNPac05kbHTWuaOrVunBeIY2Tt
2NqmqQFDcBjPUZ0jNhZYcuHQiRMLS5JutD4wbk/Ghd1NQydODGbRa7O2nV/ZOmFCD0D9gIurgzpuaA5mvzKYpW6B53JckHDCN7JonNRSH5gf2hgEO705MBhe
V1fYmnCjl9VOvrhmWmC+4sqg50m1HfJLBmQZxF6RHyQ7KbSdpREVAbDBkr3EMFJAlky3CbpbtMlM9zQHbEFGC8ekOkk45R/z1FQ8wG9zXo+phBuPxz0/m/Hi
6fzK7jJOdZFxKu36mQ40hXyksp06ybE5SHs9oUn73dGk493QpBOd0aSTbjyPJum50eZrpkzpgb94D7ZEwEcy3n0+GeC8tVPxdbScbE5auWYbVN+FHfLKJN1o
U23d5CCAKTUtE+o7eWxtz3A7v4E2MWVqS8NVQbUVdJ3tlP7ssdOf7TH92R7Sn+2e/myX9GfTrp8MhH9Ba+OEruFfUDO5uaMFx2JutHZyQyEtftaNTqhprm0e
1VHd3SwxNxqsvm5XS0cBJgy/hS5kir294TeauytWQJE9Jj+eF+uJIM/zujPkeX43ijwv3pkjz0u48VTh5EQwT56X+n+ApHsGkukJSLY7ED/WBYjvuYUdpjwa
J+a5aq+dbKAGEoGFnSTbtWmNa54WYDxtOmBLx+3jH1uJnp/tMcB4zPVjXjyT9bK+V3gveN0DjPtdAozHXS8ZHOSjTWTdaFN7DO1zvn/MgFobG65s7ZBsvKNI
O5VpQVjZhOslU9lM3PfThYwkegCc6Ao4EXcTqQ6P9ZVB5dZOD4q+rrUxYDDzda2N+WusXaA9oOhBF8muukh6bioRkFd3N8nuvddLJrq6SbqpPPtpvycv6R68
ZLp6ybqpVHCQ7uBgWtPUaUES0qb064Is1V45bmrduPraK4P+0pngIBvY3dQwqb6wPW4ob2huaR6dy/+4Hq9m81oILOpmLgSWjnWphJgbvSZaXe1WVUWnRd28
sHMt6dpCtZi/06JuJi/ORN6QadvZEHWrvGrXc6uqEm7crary/DaVeynXT1SbH7cqOtGcn1vop1xTJU3tB7ZE3bjnVlWbZ0sy1W5JxHKWrJuKtW+Ox3Kb06kc
Y7nd+e3JbNftqdx2L5V2vXSi3ZbOdHJpLLl9Xjrrepl4uy3juVUmUj9mKj7VfngmbawmYtf3Mq5v3q9t/6CYsGLx3KwJLZlw/XQsMJnMtMWc9t1Eqgtuz28j
JJHOuMm4l3cXz7ZBSMZNy/Pzzlrayt5sSCYTbjaTD8xLtVmz2ZjB4ldXVwMUEsoBCaUlhBCkIAQcUBGIe1nmq1iwDKEEygpDKF0KlBVZdBxKyUEESvcD6Dgy
Hk6AoD5Egk4UcsAAiBA4IvUgCBoE4pMpCuKfWiKKEIpAP5NExOV8Og+hU0B8Bp0qjEcvwpEQ+LS+oNME65Ih7PZH5Od0OgT/glxJgqgUgs8Kgc4Q9HMIPofP
C6MIIDWEIFR5xAAdAdCZQlCfoUKVQUgHx0M5FgR5gnzjZlAvB2xxhEdSGIKLeEwYXN0HFAe4DyUguC+X1R/PwygpuJoGCgc8vAgt6I2+4CknQMUGQShrMISP
s8effRq750I5CqJiyJlgxdfyFVQCwV4I/EdkQGkQRygjuCSE2ejD9e50GmzcTo7gTqAUpbNQNBsOlgERDICKDYQ4A3LIaAhZ/lsIqVcCBqHkVeAV4AUILQSv
hBohIdSwNWb2YkheC74HvBy8FnKEAyGHrQdQthg/WQJ+AOqS3PJHAPReAX4Y8hLbLNoEAJp+RaSoFIofQwj8BGg0dOTKYvAWhMHPgCU/B1XJxseLAJQuAejX
0My8HbKy2PjaCUDqvgBNIFJcxn8FLDWeICJl/Crewt+QG6mxGkKNeSvnJwpQLSy2qA7kzkY/8O2giUKWEUQReC9KIceXQsixfSDkmAO5QzzgID4ClKo3Dp1D
gPgcq8AHsQb7sBSfwoGy7gLEOuzBdffCwQbcC14H9TvDRIMNoeqNwp3vDY6xJQbMUcPmFaSE0A74ETyFHyEtlZP2DOLHwE9C/u44CNnwEwhZP8DobBYBcuwg
A+s2AlT5Lmw3gpxLAE02wuNd4J05VsS72A4HPJ/ochKSt4PvoOIV4IW0D69iH07iV7EfbaLKFaocb0P0Bt9FssqwPGYNASfCZExwGd9Hn2MNKQdvQ9AkkoLf
w6MU4/W0GPvA64lGA8I+CqPgTAT8CZ4miw+bND9OqgJfQ6iKCIS8tgRCNj9HEAPAX4OfofX4EvwE0XUEyS8Rb6UB20nwPILo5WABQTmnQCwhywf/mcrBr9E7
FOIdFMKNVMSzKARVgTtIqJip0EqTv2HvETAQwnqAcD7477SO+rG/3vhaQhCP0ICLwHtoKPgf9C86mfdRCMvpZ3wXhbCEyhfT6VxOZ4mFBH6DlhCOEopQCt5A
8j/DEDLWD0JWnghxOngj0b8J3kR8gwyDN5sA5IhhENLaShCX4Cs8S/wtjfqOkrdK5dSdLmIvUD14jjzzeulgBV3kmAB2mQCM8itDJoBl0nB5gFbiD+BZ8iOa
wkM/NvjXE8TVc+V14LvlVfOlg4fpKgcPUcV6+g8HNFI8QOBb5UOETRJFiDwo1xGelAhD/r7IQO9roPeHOA18iGiU4MPETxnoXxE/LeUlKYihoP+C5O2Sv6cw
6FIIPkL8I/FLMgIZWw3jYo35PWyXBB4FZPlCadrIGxKgkyB4l+Tdkn4Bwbsl/12GocpXmorQe8yK643s5sn9JErmSL5DHiLwm3KunC95rwyBP5RLJebIRfI2
uVjyCsk/UBj8sSyGipWa3nhIGgE9LtdI/kxukVDOjwRxv/wALMsflPyV8XJA/kn+RTrgI/JRiRtkeIYscsD/Ij5MRW2eTgLdBME/lTPh/l/K/oyZCiKCSLG8
GcebgpTlu3OBzVeAmott9IoUaiyeJqFmY4EpH220RrUg3ka8ieRcvEimj/SCkLOxTJndHxFw6S7JSxQvVwflvZLXypcleKXiYWoeLAg1ZK+hp/xgjqR1CqDb
kavqDZIfkbxW8cU0HyQl/0WtoXckb1DfyL+BH6PvTfizqL2Sc5eRLHtCmXqmO9p8PCt5m+QnVAShcQ76l8iy0rBw0Puw5C8kfyf5BRXBtd+bzyLwDhXB4ONl
2Qn9hYOBG43E+QbFryl+XRXhJrxNfIsqBr+p+G1VBJoFCD4Knq/epB/BC9RO+Sy8DcTPgw8QL1S8X/GHqhhLsZl4FpWAlys+pPigKoacixKI/uDPlIydA3Ey
ZFWFufnkbHyrjBZHIxc4+Ae1h+5TfEQp56LHlVCO4blshs518BsVr84thOResox7CQePq5nawRY1lG/RIciyMduVGI5t6gvwF8TPK56j+XZdhMi/83zNC3UY
NMk0vC10kJbo3bRSfkngXep12q0c8Ap9q/pvJZzPFN5W+FRJ3kP/VObqeo94Zy5Te1UfvI8wHzBBvk68SfIBVQxVUWYa4EwjpWU4EUIuwhYNMRj8T8VPaLqO
SPKzmjfqb+gZLUI3a/Cg2RrKWSYh5ml9fy7+VRK8Xe/SDj+nQziiIjxDhyDCyzVmaizVkvus0AZQkm/RJrq39HmYQ2E+sQQ8z4TI72kDpw9E2yuj8tScTD/W
EB6Us1wPFTvlBbxXb5PgT/SX+pf8oQ5hpR7Jq3UIBihSn5h7a/DgTzV/o3mDrsEpn2s+ovlRHYY0/as36G6IzfpsPpe3Sv5ec4ZvtIqxlYZzfQl4hsXn8Gyr
GLQaQkTe0eDz3zXR7tAQ+7Teqc07ZwzPtXZoh5dYIfAK6w2Nl3XxS7qEL+PNOgxebZl+0Nv0g3ojHOVs0qPFbxZbm/RvHPBD1n6Nx3TVRl3tgO/RvEqbqg9D
9AUflvyp5setBIaBv9B0McC/5K81N9M9AHgUf6f5an7RKsJxkHfhctM6x5u+94GEmAL+o/WwnmHxCxa/ZoXBf7L4ZkuuwjxT79b/SIjVwN14wfpWvmUp52H1
CMQ1c61HFfgda/orloOP9VNwUDvf4kUWv2+9Aoy/0+JlFu+3wlAV5irI9brK43IZ+swy3Uo53+m7lVir3rVeUuDPrPvUXsvBUf2gcrAAH1qzAT7+9wcs/s7i
h60PgGsPWnzU4sesQmr24XOLT+Eb7FuB9/CVxeU80w6D7jMd5DlrM8RW6ynwbHsVwHPt7Ra2WM/jSWsbeDf4fhPtAtswb65b6xtA9INy1lpvQ9xnvYszwCvt
Ny2ssfbgXmuveYcssHieZbgPQZSBv1G81i6HD/7Amp7h/RZfevVZ/A+Lf8Ub7Yh5ia3BeYbviwzfdyqI0eBPrZXWYYsfsPlpOwz+2uJnbHkvNiuIVvCPkn4N
HFZHLAf8om1uqTslxFaCrHyNIHaQ6Se7bIg3CHsJch42mmIccpt5n5YvNr/1WzZA95vs327LIfPtJ6VwzL1l5+4tM/mAmVxkr7N3aj4kF6h5Ni+0+X1bDlEQ
/IG92sZStdjmRTYfsOWQlyUEf2xvthfavNReYIMP2nyPnWvR6kH0NmzIsodsiIGmJZ66Qq1WUE6fN6SZ3mibC4j+AMHf2nzEpOgW02l/sPn6XmH0hSx/OYf7
pl7A/wI=
"# 6940
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax146103».«WordStructure».«existsUnique_wordStructure»

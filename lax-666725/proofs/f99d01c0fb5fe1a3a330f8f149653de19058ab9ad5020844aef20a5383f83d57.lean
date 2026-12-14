-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax666725.BPPSubsetPP.BPP_subset_PP  ←  Lax666725Proofs.BPP_subset_PP
-- Lax666725.OneSidedSubsetBPP.RP_union_coRP_subset_BPP  ←  Lax666725Proofs.RP_union_coRP_subset_BPP
-- Lax666725.ZPPSubsetBPP.ZPP_subset_BPP  ←  Lax666725Proofs.ZPP_subset_BPP
-- Lax666725.ZPPSubsetOneSided.ZPP_subset_RP_inter_coRP  ←  Lax666725Proofs.ZPP_subset_RP_inter_coRP

import Lean
import Init.Classical
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.Data.Bool
import Init.Data.Cast
import Init.Data.Zero
import Mathlib.Order.Basic
import Mathlib.Order.Notation
import Init.Data.Int.Basic
import Init.Data.List.OfFn
import Init.Data.Nat.Basic
import Init.Data.Option.Basic
import Init.Data.Option.Lemmas
import Init.Data.Rat.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.Rat
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Basic
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.Order.ZeroLEOne
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Algebra.Ring.Rat
import Mathlib.Computability.TuringMachine.PostTuringMachine
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Finset.Filter
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.Nat.Init
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Operations
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Embedding.Basic
import Mathlib.Order.BooleanAlgebra.Basic
import Mathlib.Order.BooleanAlgebra.Set
import Mathlib.Order.Defs.PartialOrder
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Ineq
import Mathlib.Tactic.NormNum.Inv
import Mathlib.Tactic.NormNum.Result
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.GroupWithZero.Units.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.GroupWithZero.Defs
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Order.Ring.Rat
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Normed.Field.Basic
import Mathlib.Analysis.Normed.Field.Lemmas
import Mathlib.Analysis.Normed.Ring.Basic
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Basic
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.Order.Ring.Unbundled.Rat
import Mathlib.Data.Nat.Cast.Order.Basic
import Mathlib.Data.Nat.Cast.Order.Ring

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
fXoHnFTV9f/93vvemznvvZnZ2Z3dVYxtTSzJ+HPqlhTjRiwkisTVaAL+9r/szsIkW3CLMcnv94tUESkiTRBpIiJIEQXsKIqCKChKURQpFpAmYsEC/j1vtrzZ
xfjxs3feueeee+65p18+u6Zv375FzUXhSLjoqqpbE/FEWTxSdFPYgUXDRX0a6/7R0Fifrqq7Ll2fap+IhYtuaGyqaf/ktenmFtfn7xob61zIV1U1DGitGpBy
YVSk3PhXVd1aXFxcEku2w0rDRX2aGvtX9U/XpZtb0tVXV1UPTDekmtvny8JFlzY2NaWqs6i4ft/q+t3f9btXba3r67Kb2z+S4aKWplY3h1en6vunmpoHpgd1
yKMkXFSfqm//LAkXpRuaW7rjlYWL2vjtkEEkXFT/NxfxDRNcH390/a6qGzSwqn+WcC5PN7T8Y5CbterGhpamTgnzEeuqGtz0ezUMrOqfbkm57yjdkG5JV9Vl
QQa1Zu3U2lDdkm5saAfFo+Giy+r7p2pq0g0Duq6rbEhVdt22t5vLnpe3NlyV/lsHKJ5kzjs+o7FwUeUlHZMlLLSWgXXpjtuKl4aLela1VHV8lzkcukkmWNeq
mtPVDqChKJyIhmPJ0lhpIloaLWtH4o0G/mPApS0dSpGIZ0AdyxLhaNR1aL7Xtq26nT9WGi6qSdVWtda5RdfSVNXQnHYLjy+zY78y91mTkXBRZbqhJdXU0Hkd
yWg2S8lYONJJ6brWJhcLyUS46LqrO+w0meymcJFwUXNVfapyYFVdS7MLeLPr9zWDurDbp6mxxk2zoqW+44jJcFFtVV1zxwbJsnBRQ2O2hrv1uDlVV+ue61T4
WFd1jXXXzdhJJcrQqppbqhqqs+zUbRhu9i+tHeDmdkCqpad7urklNSibBZcxMKCp1S2c6sZ0Q4ckE+Gi2sa6mjo3PT6Ca76+yu0P+jQ1VqdqWpvcjG94pMPb
xbq4h/put9nicr8Rt192W19VBwOlpRklrkjVp5uyjbextSXb6rvqSFO27+kgWRIuSt3SuWEiXFSXahjQMtAFaKy9vMF9KDfX/H2pW4iRcFF5lgSyD82gbF4Z
4uagJO5SaJ4c1B4yWv7hdvKu39dWuU9+Zc/0LR3uKFISLhroAkQyEszGKc4AXTCWdHVVZ/TrwOld1XJpVXMXR97c6dmj0Tiv7AyjDqA2XdeSct/ApXVVzc3p
6s5TR6PFzkkH9UxVp2uq+telsgi0NmQdoU+6c7aszbF1iyfOkdqpXXaz69LLHJay8JPdILFk9kFKWc4NNY316X+mak6eQUR5ze/69HHF0sbaPk1Z8eqyW9PN
WYp51WWdy8tY+7rJ/Cr3XV9T6zKIaJzVKQvSvigLrzRcdH1D/8bWhppUzWVNTY1NnQSS4aJOhpmd6zrnSsJFdd0pd2KUOqetaO3fnGrpJBJ14lefPpXNzkRl
ljxc52lwwkOkY1XclTH1aWpsrG3upJjg4F9d19qcbmwztQYGJ8OxslgykigujRd34BZ3C4zRREl2GIomSsNlHVLP6Hqq+Rq3ZxxYXuRGSHNu4pqua6lsrK1s
+9v9yvo0pRqbarJUvkseEHXiW6ozEYgmi8NFvRub6nu31nfCWGTNvXtfW9XCm3VJ5nqmb0mzRLr6wyhHhpbGk7hJBtWmU3Wd5lkcZdQfo+TYdxZ6vJ1yNpn2
g1/eDVqXbkhVNV3jlkYHdq/mipamdHWLM5uquTbrDK6j17i8lRte3+qOFFde3fkZLeE7vLo1OzFsbrkyG9Qz3dzS5LqUEud43Ze14V1T203UfJTm7lLr1dDJ
cYmj97dkz17TkHKcYCeWc2e9svB6pm/JoF7d2NCY7pRrabQNtysVl1J0XRJvu+eTEYyEi65oamwddEO6ZeBfUp2KHi1NurWjC8mMlp18YTJc1JSqrcu6tV7N
bkdV6qyubLvKrtdbxZbVOyuuldfUdOx1TWdEjZZxSG4sr6nJsNdlmsOj+77KEm3YJ6PlEl/2omJedG3Xe28Lmt3x3TqabrilclBjc7eFlw6sanKLjEOuS59L
w0XXNKQq0l09diwSCxdd6/bY5Q01WZPVjVnTlzbWD3KloMWM4IK0+eQsLM46uuZPP+KaY1HOrVJ1Vf1TbpvZsMz10ZEycxHCm2ctrs5UvJUNje60PPuru3vu
zGmjpe4qJMb5wI/xGoucLIzEYtFwNMYListi0Q7c7vVVLNalwIrFEuF43BUzOjGLs5iKlfwHpkpPzlTZSZiKR7ozFe9SYsXisXA84bLDhpqmVLVLdI21lamb
s0JJNNlWmLiweje6be+67MBT3dgwoKnrd3nTgK6gy1sbzsu+1MqseisSLkrdXOmuqjLNiEpHRSvTnW2NGKcAlc3p+kGVUbcaNLWm3Ggcr7IKurYCr+uJI+3w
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
"# 20024
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax666725».«BPPSubsetPP».«BPP_subset_PP»
#check «Lax666725».«OneSidedSubsetBPP».«RP_union_coRP_subset_BPP»
#check «Lax666725».«ZPPSubsetBPP».«ZPP_subset_BPP»
#check «Lax666725».«ZPPSubsetOneSided».«ZPP_subset_RP_inter_coRP»

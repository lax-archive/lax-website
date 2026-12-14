-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax755887.LeaderControls.equivariance_has_model  ←  Lax755887Proofs.LeaderElection.equivariance_has_model
-- Lax755887.LeaderControls.no_common_model  ←  Lax755887Proofs.LeaderElection.no_common_model
-- Lax755887.LeaderControls.uniqueness_has_model  ←  Lax755887Proofs.LeaderElection.uniqueness_has_model
-- Lax755887.LimitDeciderControls.accepted_computable  ←  Lax755887Proofs.LimitDecider.accepted_computable
-- Lax755887.LimitDeciderControls.halting_not_computable  ←  Lax755887Proofs.LimitDecider.halting_not_computable
-- Lax755887.MergeControl.no_linear_bound  ←  Lax755887Proofs.MergeCost.no_linear_bound
-- Lax755887.PersistentQueueControls.actual_work  ←  Lax755887Proofs.PersistentQueue.actual_work
-- Lax755887.PersistentQueueControls.dequeue_charge  ←  Lax755887Proofs.PersistentQueue.dequeue_charge
-- Lax755887.ReusedKeyControls.complement  ←  Lax755887Proofs.ReusedKey.complement
-- Lax755887.ReusedKeyControls.rekey  ←  Lax755887Proofs.ReusedKey.rekey
-- Lax755887.ReusedKeyControls.xor_attack_succeeds  ←  Lax755887Proofs.ReusedKey.xor_attack_succeeds
-- Lax755887.StutteringControls.terminal_cycle  ←  Lax755887Proofs.Stuttering.terminal_cycle

import Lean
import Init.Core
import Init.Prelude
import Init.SimpLemmas
import Init.SizeOf
import Init.Data.Bool
import Init.Data.Cast
import Init.Data.NeZero
import Init.Data.Zero
import Mathlib.Algebra.NeZero
import Mathlib.Computability.Halting
import Mathlib.Computability.Partrec
import Mathlib.Computability.PartrecCode
import Mathlib.Computability.RE
import Mathlib.Data.Part
import Mathlib.Logic.Denumerable
import Mathlib.Logic.ExistsUnique
import Init.Data.Fin.Basic
import Init.Data.Fin.Lemmas
import Init.Data.Int.Basic
import Init.Data.List.Basic
import Init.Data.List.FinRange
import Init.Data.List.Lemmas
import Init.Data.Nat.Basic
import Init.Data.Nat.Lemmas
import Init.Data.Option.Basic
import Init.Data.Rat.Basic
import Mathlib.Algebra.CharP.Defs
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Field.Rat
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Basic
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.GroupWithZero.Nat
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Nat
import Mathlib.Algebra.Ring.Rat
import Mathlib.Computability.Primrec.Basic
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.Nat.Init
import Mathlib.Data.Rat.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Tactic.NormNum.Basic
import Mathlib.Tactic.NormNum.Eq
import Mathlib.Tactic.NormNum.Inv
import Mathlib.Tactic.NormNum.Result
import Init.Data.Nat.Div.Basic
import Mathlib.Algebra.Group.Int.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.GroupWithZero.Units.Basic
import Mathlib.Algebra.Ring.Int.Defs
import Mathlib.Data.Int.Cast.Defs
import Mathlib.Data.Nat.Cast.Defs
import Mathlib.Algebra.BigOperators.Group.List.Defs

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
QxzQtfTeWfy5jQWVTaa+u+3N1P8/
"# 26574
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax755887».«LeaderControls».«equivariance_has_model»
#check «Lax755887».«LeaderControls».«no_common_model»
#check «Lax755887».«LeaderControls».«uniqueness_has_model»
#check «Lax755887».«LimitDeciderControls».«accepted_computable»
#check «Lax755887».«LimitDeciderControls».«halting_not_computable»
#check «Lax755887».«MergeControl».«no_linear_bound»
#check «Lax755887».«PersistentQueueControls».«actual_work»
#check «Lax755887».«PersistentQueueControls».«dequeue_charge»
#check «Lax755887».«ReusedKeyControls».«complement»
#check «Lax755887».«ReusedKeyControls».«rekey»
#check «Lax755887».«ReusedKeyControls».«xor_attack_succeeds»
#check «Lax755887».«StutteringControls».«terminal_cycle»

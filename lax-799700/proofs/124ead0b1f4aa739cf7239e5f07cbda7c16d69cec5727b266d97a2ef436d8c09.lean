-- Lax complete proofs
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d
-- Includes all supporting Lax proofs and definitions.
-- Lean checks the encoded kernel terms below. For tactic scripts, see the original proof sources.
-- Statements and their selected proofs
-- Lax799700.CliqueFamily.clique_iff  ←  Lax799700Proofs.Bridge.CliqueFamily.clique_iff
-- Lax799700.CliqueFamily.hasLargeClique_iso  ←  Lax799700Proofs.Bridge.CliqueFamily.hasLargeClique_iso
-- Lax799700.CliqueFamily.hasLargeIndependentSet_iso  ←  Lax799700Proofs.Bridge.CliqueFamily.hasLargeIndependentSet_iso
-- Lax799700.CliqueFamily.hasSmallVertexCover_iso  ←  Lax799700Proofs.Bridge.CliqueFamily.hasSmallVertexCover_iso
-- Lax799700.CliqueFamily.indSet_iff  ←  Lax799700Proofs.Bridge.CliqueFamily.indSet_iff
-- Lax799700.CliqueFamily.vertexCover_iff  ←  Lax799700Proofs.Bridge.CliqueFamily.vertexCover_iff
-- Lax799700.Feedback.feedbackArcSet_iff  ←  Lax799700Proofs.Bridge.Feedback.feedbackArcSet_iff
-- Lax799700.Feedback.feedbackVertexSet_iff  ←  Lax799700Proofs.Bridge.Feedback.feedbackVertexSet_iff
-- Lax799700.Feedback.hasSmallFeedbackArcSet_iso  ←  Lax799700Proofs.Bridge.Feedback.hasSmallFeedbackArcSet_iso
-- Lax799700.Feedback.hasSmallFeedbackSet_iso  ←  Lax799700Proofs.Bridge.Feedback.hasSmallFeedbackSet_iso
-- Lax799700.NaeSat.naeSat_iff  ←  Lax799700Proofs.Bridge.NaeSat.naeSat_iff
-- Lax799700.NaeSat.naeSatisfiable_iso  ←  Lax799700Proofs.Bridge.NaeSat.naeSatisfiable_iso
-- Lax799700.NaeThreeSat.nae3Sat_iff  ←  Lax799700Proofs.Bridge.NaeThreeSat.nae3Sat_iff
-- Lax799700.NaeThreeSat.naeThreeSatisfiable_iso  ←  Lax799700Proofs.Bridge.NaeThreeSat.naeThreeSatisfiable_iso
-- Lax799700.SubgraphIso.hasSubgraphIso_iso  ←  Lax799700Proofs.Bridge.SubgraphIso.hasSubgraphIso_iso
-- Lax799700.SubgraphIso.subgraphIso_iff  ←  Lax799700Proofs.Bridge.SubgraphIso.subgraphIso_iff
-- Lax799700.ThreeColorability.threeCol_iff  ←  Lax799700Proofs.Bridge.ThreeColorability.threeCol_iff
-- Lax799700.ThreeColorability.threeColorable_iso  ←  Lax799700Proofs.Bridge.ThreeColorability.threeColorable_iso
-- Lax799700.ThreeSat.threeSat_iff  ←  Lax799700Proofs.Bridge.ThreeSat.threeSat_iff
-- Lax799700.ThreeSat.threeSatisfiable_iso  ←  Lax799700Proofs.Bridge.ThreeSat.threeSatisfiable_iso

import Lean
import Init.Core
import Init.Prelude
import Init.PropLemmas
import Init.SimpLemmas
import Init.Data.NeZero
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Init.Data.Fin.Basic
import Init.Data.List.Basic
import Init.Data.List.FinRange
import Init.Data.Nat.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Defs
import Mathlib.Data.FunLike.Basic
import Mathlib.Data.FunLike.Equiv
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Defs
import Mathlib.Data.SetLike.Basic
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Prod
import Mathlib.Logic.IsEmpty.Defs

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
jLx3gFTVvTh+P+fcOzOfKdtm++wOZpNYJ3m3l5cmGltiIWrMe8+f4W1gkU1wwWUx5r28hN57VZoIqGCjKggqgg0UO0ixIFKliQVRVPjmc2dn5s6dQX/7x+y9
555zPuV8zqedsvlVuPnmm5v6N6XkVNPVzXdajmPJctMtKbdMSTVd2qf19gEtlzff1trnb5liNdV0W3P7X1p6XtHe3K/39S19Mh/kVFNz5llPNXW/OPNipJq6
t7Z1tLS3NWcrm6mm7r3/dqv72taUslJyrpdrmzsy1bRUU3PPP3sgXNfL81VRUk19vQVyqqm1rX+HWym/lzTKxWnwtL68tb1/x3XtPVvaszBMYk3brQOab23J
llmpptv+4ml2Z/aL4yVcLcZWtRhf25pSqppSdMVWdN0w7UxdLc2mSzuyEFQ9n3OqkbJyiFx2W78O70gRN67qf31Ln+aO1r5tzX2uKaSaiPFW8eCjq5ahWqql
qhlGygX4aEo+PpqaMr2j0aul/aq2/h3NbT1aPAy7qn8+plYG1bziNPscWTccKwvPSjV1a+/7pz4tt/XPltmppl+39Gjt39q3rfObtwufdGRlVPGOla4WAaZr
PmBtTSldTymObpiarDoZodWNAr7oPgnXrZSWQdfxic+Vffv07O957+pp5HiG6YaO9gE9Oga0eznZ2r9v99a2O5rbW5vbvPPgEk8fipV7VmVPh5fdPqD1Du+w
9OrlEZ60lF7X5sWs55/7eV5/63257M7W/h1eMm7wNmzr6XnzjvC1XmquviyrIOxUU58W39BdfVn+ZL+hJftmKammth7N7T29BX17dWvPn/W3ds2pE+JARu77
eypdc4WnUqdc5M9hyyo+hy07pVmyrWqaIWdmgeUUyIYt58uGrXjncLPsobBZyWpRzcX2mmYvz69p7mhvzfVrppruaOlxqYecziK/Xrjt1mv8CvGaKzxFnbQ4
Kgm5LWf0kaMU0OKo+bQ4WpYWNdV0ZXP/q5vbb21JM8vTtaJpjqVZjmNk+jELu7Z8XdvZKeSq6rbWjpxKLtQKiqycVS0osuqXDkV2zURHj97dFQ+Hu3nH3K8L
FNlMqaZsW6amKNl+rAJKFNnOJ0WRnVSGqUaeHlLIqBXaYkUtAl3RCqEreiF0xfBBV8yUoWd0gtmpH9yadlHgThHgqlwIXC2UD0X1CYiiainDYyJu69vRekd2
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
"# 62063
  let declarations ← Lean.ofExcept <| LaxProofExport.decode data
  for declaration in declarations do
    Lean.addDecl declaration

-- Theorems with no remaining Lax axioms
#check «Lax799700».«CliqueFamily».«clique_iff»
#check «Lax799700».«CliqueFamily».«hasLargeClique_iso»
#check «Lax799700».«CliqueFamily».«hasLargeIndependentSet_iso»
#check «Lax799700».«CliqueFamily».«hasSmallVertexCover_iso»
#check «Lax799700».«CliqueFamily».«indSet_iff»
#check «Lax799700».«CliqueFamily».«vertexCover_iff»
#check «Lax799700».«Feedback».«feedbackArcSet_iff»
#check «Lax799700».«Feedback».«feedbackVertexSet_iff»
#check «Lax799700».«Feedback».«hasSmallFeedbackArcSet_iso»
#check «Lax799700».«Feedback».«hasSmallFeedbackSet_iso»
#check «Lax799700».«NaeSat».«naeSat_iff»
#check «Lax799700».«NaeSat».«naeSatisfiable_iso»
#check «Lax799700».«NaeThreeSat».«nae3Sat_iff»
#check «Lax799700».«NaeThreeSat».«naeThreeSatisfiable_iso»
#check «Lax799700».«SubgraphIso».«hasSubgraphIso_iso»
#check «Lax799700».«SubgraphIso».«subgraphIso_iff»
#check «Lax799700».«ThreeColorability».«threeCol_iff»
#check «Lax799700».«ThreeColorability».«threeColorable_iso»
#check «Lax799700».«ThreeSat».«threeSat_iff»
#check «Lax799700».«ThreeSat».«threeSatisfiable_iso»

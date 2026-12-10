-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Deriving.Basic
import Lean.Elab.Deriving.Util
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic

-- Lax185574.Encoding
section
namespace Lax185574.Encoding

universe u

/-- An encoding of the values of `α` as lists of natural numbers. -/
class Encode (α : Type u) where
  /-- The list of numbers encoding a value. -/
  encode : α → List ℕ

export Encode (encode)

/-- A natural number is encoded as itself. -/
instance : Encode ℕ where
  encode n := [n]

section Deriving

open Lean Elab Command Meta Term Deriving

open Lean.Parser.Term

/-- The match expression of the derived encoding function: one
alternative per constructor, whose right-hand side is the constructor
number (if there are several constructors) followed by the encodings of
the explicit arguments that are not proofs. Recursive arguments are
encoded by a recursive call. -/
def mkEncodeMatch (ctx : Deriving.Context) (header : Header) (indVal : InductiveVal) :
    TermElabM Term := do
  let discrs ← mkDiscrs header indVal
  if indVal.ctors.isEmpty then
    return ← `(nomatch $(mkIdent header.targetNames[0]!):ident)
  let mut alts : Array (TSyntax ``matchAlt) := #[]
  for ctorName in indVal.ctors, ctorIdx in [0:indVal.ctors.length] do
    let ctorInfo ← getConstInfoCtor ctorName
    let alt : TSyntax ``matchAlt ← forallTelescopeReducing ctorInfo.type fun xs resultType => do
      let mut patterns : Array Term := #[]
      for _ in [0:indVal.numIndices] do
        patterns := patterns.push (← `(_))
      let mut ctorArgs : Array Term := #[]
      for _ in [0:indVal.numParams] do
        ctorArgs := ctorArgs.push (← `(_))
      let mut parts : Array Term := #[]
      if indVal.ctors.length > 1 then
        parts := parts.push (← `([$(quote ctorIdx)]))
      for i in [0:ctorInfo.numFields] do
        let x := xs[indVal.numParams + i]!
        let a := mkIdent (← mkFreshUserName `a)
        ctorArgs := ctorArgs.push a
        let decl ← x.fvarId!.getDecl
        let xTy ← whnf decl.type
        if ← isProp decl.type then
          continue
        unless decl.binderInfo.isExplicit do
          unless resultType.containsFVar x.fvarId! do
            throwError "deriving Encode: the implicit argument {decl.userName} of \
              {ctorName} is not determined by the type of the constructor"
          continue
        match xTy.getAppFn with
        | .const declName .. =>
          if declName == indVal.name then
            parts := parts.push (← `($(mkIdent ctx.auxFunNames[0]!) $a:ident))
          else
            parts := parts.push (← `(Encode.encode $a:ident))
        | _ => parts := parts.push (← `(Encode.encode $a:ident))
      patterns := patterns.push (← `(@$(mkIdent ctorName):ident $ctorArgs:term*))
      let rhs : Term ← if parts.isEmpty then `(([] : List Nat))
        else parts[1:].foldlM (fun acc p => `($acc ++ $p)) parts[0]!
      `(matchAltExpr| | $[$patterns:term],* => $rhs:term)
    alts := alts.push alt
  `(match $[$discrs],* with $alts:matchAlt*)

/-- The commands defining the encoding function of the inductive type
`declName` and its `Encode` instance. -/
def mkEncodeInstanceCmds (declName : Name) : TermElabM (Array Syntax) := do
  let ctx ← mkContext ``Encode "encode" declName
  if ctx.usePartial then
    throwError "deriving Encode: mutual and nested inductive types are not supported"
  let indVal := ctx.typeInfos[0]!
  let header ← mkHeader ``Encode 1 indVal
  let body ← mkEncodeMatch ctx header indVal
  let fn ← `(def $(mkIdent ctx.auxFunNames[0]!):ident $(header.binders):bracketedBinder* :
      List Nat := $body:term)
  return #[fn] ++ (← mkInstanceCmds ctx ``Encode #[declName])

/-- The deriving handler for `Encode`. -/
def mkEncodeHandler (declNames : Array Name) : CommandElabM Bool := do
  unless ← declNames.allM isInductive do
    return false
  for declName in declNames do
    let cmds ← liftTermElabM <| mkEncodeInstanceCmds declName
    cmds.forM elabCommand
  return true

initialize registerDerivingHandler ``Encode mkEncodeHandler

end Deriving

end Lax185574.Encoding
end

-- Lax185574.Graphs
section
namespace Lax185574.Graphs

/-- A graph on the vertices `0, 1, …, n - 1`. -/
structure Graph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The adjacency relation. -/
  Adj : Fin n → Fin n → Prop
  /-- Adjacency is symmetric. -/
  symm : ∀ u v, Adj u v → Adj v u
  /-- No vertex is adjacent to itself. -/
  loopless : ∀ v, ¬ Adj v v

end Lax185574.Graphs
end

-- Lax185574.FirstOrderLogic
section
namespace Lax185574.FirstOrderLogic

open Lax185574.Graphs

/-- First-order formulas on graphs with colors from `K`, whose free
variables are among `x₀, …, x_{n-1}`. -/
inductive Formula (K : Type) : ℕ → Type
  /-- `xᵢ` and `xⱼ` are adjacent. -/
  | adj {n : ℕ} (i j : Fin n) : Formula K n
  /-- `xᵢ` and `xⱼ` are equal. -/
  | eq {n : ℕ} (i j : Fin n) : Formula K n
  /-- Negation. -/
  | not {n : ℕ} (φ : Formula K n) : Formula K n
  /-- Conjunction. -/
  | and {n : ℕ} (φ ψ : Formula K n) : Formula K n
  /-- `∃ xₙ φ`: some vertex can be assigned to `xₙ` so that `φ` holds. -/
  | ex {n : ℕ} (φ : Formula K (n + 1)) : Formula K n
  /-- `xᵢ` has the color `c`. -/
  | color {n : ℕ} (c : K) (i : Fin n) : Formula K n

/-- The formula `φ` holds in the graph `G` with the coloring `col`, when
the free variable `xᵢ` is assigned the vertex `a i`. -/
def Formula.Holds {K : Type} (G : Graph) (col : K → Set (Fin G.n)) :
    {n : ℕ} → Formula K n → (Fin n → Fin G.n) → Prop
  | _, .adj i j, a => G.Adj (a i) (a j)
  | _, .eq i j, a => a i = a j
  | _, .not φ, a => ¬ φ.Holds G col a
  | _, .and φ ψ, a => φ.Holds G col a ∧ ψ.Holds G col a
  | _, .ex φ, a => ∃ v : Fin G.n, φ.Holds G col (Fin.snoc a v)
  | _, .color c i, a => a i ∈ col c

/-- A sentence: a formula without colors and without free variables. -/
abbrev Sentence : Type := Formula Empty 0

/-- The sentence `φ` holds in the graph `G`. -/
def Models (G : Graph) (φ : Sentence) : Prop :=
  φ.Holds G Empty.elim Fin.elim0

@[inherit_doc] scoped infix:50 " ⊨ " => Models

end Lax185574.FirstOrderLogic
end

-- Lax3.FirstOrder
section
namespace Lax3.FirstOrder.Sat
end Lax3.FirstOrder.Sat

namespace Lax3.FirstOrder.rank
end Lax3.FirstOrder.rank

namespace Lax3.FirstOrder

/-- Formulas of first-order logic over the adjacency signature, with
`k` free variables. Variables are `Fin k`, and the quantifier binds the
*new last* index. -/
inductive FO : ℕ → Type
  /-- The vertices `i` and `j` are adjacent. -/
  | adj {k : ℕ} (i j : Fin k) : FO k
  /-- The vertices `i` and `j` are equal. -/
  | eq {k : ℕ} (i j : Fin k) : FO k
  /-- Negation. -/
  | not {k : ℕ} (φ : FO k) : FO k
  /-- Conjunction. -/
  | and {k : ℕ} (φ ψ : FO k) : FO k
  /-- There is a vertex satisfying `φ`, bound at the last index. -/
  | ex {k : ℕ} (φ : FO (k + 1)) : FO k

variable {n : ℕ}

end Lax3.FirstOrder
end

-- Lax185574.Encodings
section
namespace Lax185574.Encodings

open Lax185574.Encoding Lax185574.Graphs Lax185574.FirstOrderLogic

universe u

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Bool, ``_root_.Fin, ``_root_.Prod, ``_root_.Sum, ``_root_.Option, ``_root_.Int, ``_root_.Rat, ``_root_.Empty, ``_root_.Lax185574.FirstOrderLogic.Formula, ``_root_.Lax3.FirstOrder.FO] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- A list is encoded by its length, followed by the encodings of its
entries. -/
instance {α : Type u} [Encode α] : Encode (List α) where
  encode l := l.length :: (l.map encode).flatten

/-- A family indexed by `Fin n` is encoded as the list of its members. -/
instance {α : Type u} {n : ℕ} [Encode α] : Encode (Fin n → α) where
  encode f := encode (List.ofFn f)

/-- A finite set is encoded by the list of the encodings of its elements,
in increasing lexicographic order. -/
instance {α : Type u} [Encode α] : Encode (Finset α) where
  encode S := encode ((S.image encode).sort (· ≤ ·))

/-- A number `d` or `∞` is encoded as one number, `d + 1` for `d` and
`0` for `∞`. -/
instance : Encode ℕ∞ where
  encode d := [if d = ⊤ then 0 else d.toNat + 1]

open Classical in
/-- A graph of mathlib on `Fin n` is encoded by the family of the
neighborhoods of its vertices. -/
noncomputable instance {n : ℕ} : Encode (SimpleGraph (Fin n)) where
  encode H := encode fun v : Fin n => Finset.univ.filter (H.Adj v)

open Classical in
/-- A graph is encoded by the family of the neighborhoods of its
vertices. -/
noncomputable instance : Encode Graph where
  encode G := encode fun v : Fin G.n => ({u | G.Adj v u} : Finset (Fin G.n))

end Lax185574.Encodings
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.PartialGraphs
section
namespace Lax185574.PartialGraphs.Rel
end Lax185574.PartialGraphs.Rel

namespace Lax185574.PartialGraphs.PartialGraph.structure
end Lax185574.PartialGraphs.PartialGraph.structure

namespace Lax185574.PartialGraphs.Rel.color
end Lax185574.PartialGraphs.Rel.color

namespace Lax185574.PartialGraphs.Rel.edge
end Lax185574.PartialGraphs.Rel.edge

namespace Lax185574.PartialGraphs.Rel.nonEdge
end Lax185574.PartialGraphs.Rel.nonEdge

namespace Lax185574.PartialGraphs

open FirstOrder FirstOrder.Language

open Lax185574.GaifmanGraph

universe z

/-- A partial graph on the vertex type `V`: disjoint edges and
non-edges, and one color per vertex. -/
structure PartialGraph (V : Type z) where
  /-- The edges `E(G)`. -/
  edge : SimpleGraph V
  /-- The non-edges `N(G)`. -/
  nonEdge : SimpleGraph V
  /-- No pair is both an edge and a non-edge. -/
  disjoint : Disjoint edge nonEdge
  /-- The color of each vertex. -/
  color : V → ℕ

variable {V : Type z}

namespace PartialGraph

end PartialGraph

open Lax185574.Encoding in
/-- A partial graph on `Fin n` is encoded by the family of its colors,
then its edges and then its non-edges, each graph as in
`Lax185574.Encodings`. So the encoding is `n` and the `n` colors, then
`n` and for every vertex in order the set of its neighbors along edges,
then `n` and for every vertex the set of its neighbors along non-edges.
It is determined by the partial graph and has length O(‖G‖). Running
times are stated in terms of ‖G‖, which is only meaningful for an
encoding without padding. The edges and non-edges are relations, so the
encoding is not derived. -/
noncomputable instance {n : ℕ} : Encode (PartialGraph (Fin n)) where
  encode G := encode (G.color, G.edge, G.nonEdge)

end Lax185574.PartialGraphs
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences

open Lax185574.PartialGraphs

universe z

variable {V : Type z}

/-- The pairs `P^G Q^G`: distinct vertices, one of color `P` and the
other of color `Q`. -/
def between (G : PartialGraph V) (P Q : ℕ) : SimpleGraph V :=
  SimpleGraph.fromRel fun x y => G.color x = P ∧ G.color y = Q

/-- `merge_{P,Q}(G)`: the vertices of color `Q` get color `P`. -/
def merge (G : PartialGraph V) (P Q : ℕ) : PartialGraph V :=
  { G with color := fun v => if G.color v = Q then P else G.color v }

/-- `resolve⁺_{P,Q}(G)`: the unresolved pairs in `P^G Q^G` become
edges. -/
def resolvePos (G : PartialGraph V) (P Q : ℕ) : PartialGraph V where
  edge := G.edge ⊔ (between G P Q \ G.nonEdge)
  nonEdge := G.nonEdge
  disjoint := disjoint_sup_left.2 ⟨G.disjoint, disjoint_sdiff_self_left⟩
  color := G.color

/-- `resolve⁻_{P,Q}(G)`: the unresolved pairs in `P^G Q^G` become
non-edges. -/
def resolveNeg (G : PartialGraph V) (P Q : ℕ) : PartialGraph V where
  edge := G.edge
  nonEdge := G.nonEdge ⊔ (between G P Q \ G.edge)
  disjoint := disjoint_sup_right.2 ⟨G.disjoint, disjoint_sdiff_self_right⟩
  color := G.color

open Lax185574.Encoding

/-- One step of a construction sequence. -/
inductive Step
  /-- `merge_{P,Q}`. -/
  | merge (P Q : ℕ)
  /-- `resolve⁺_{P,Q}`. -/
  | resolvePos (P Q : ℕ)
  /-- `resolve⁻_{P,Q}`. -/
  | resolveNeg (P Q : ℕ)

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.ConstructionSequences.Step] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- The partial graph obtained by applying a step. -/
def apply (G : PartialGraph V) : Step → PartialGraph V
  | .merge P Q => merge G P Q
  | .resolvePos P Q => resolvePos G P Q
  | .resolveNeg P Q => resolveNeg G P Q

/-- The partial graph with no resolved pairs and the given colors. -/
def unresolved (color : V → ℕ) : PartialGraph V where
  edge := ⊥
  nonEdge := ⊥
  disjoint := disjoint_bot_left
  color := color

/-- A construction script on `Fin n`: the colors of the initial partial
graph, which has no resolved pairs, and the steps. -/
structure Script (n : ℕ) where
  /-- The colors of the initial partial graph. -/
  colors : Fin n → ℕ
  /-- The steps, in order. -/
  steps : List Step

-- Invoke the original deriving handler without a separate module import.
run_cmd do
  unless ← _root_.Lax185574.Encoding.mkEncodeHandler #[``_root_.Lax185574.ConstructionSequences.Script] do
    throwError "Dependency cone: deriving handler declined the target types"

/-- The sequence produced by a script: the initial partial graph
followed by the results of the steps. -/
def Script.run {n : ℕ} (σ : Script n) : List (PartialGraph (Fin n)) :=
  σ.steps.scanl apply (unresolved σ.colors)

/-- The list `y` encodes the sequence `s` of partial graphs on `n`
vertices: it is the encoding of a script that produces `s`. -/
def EncodesSequence {n : ℕ} (y : List ℕ) (s : List (PartialGraph (Fin n))) :
    Prop :=
  ∃ σ : Script n, y = encode σ ∧ s = σ.run

end Lax185574.ConstructionSequences
end

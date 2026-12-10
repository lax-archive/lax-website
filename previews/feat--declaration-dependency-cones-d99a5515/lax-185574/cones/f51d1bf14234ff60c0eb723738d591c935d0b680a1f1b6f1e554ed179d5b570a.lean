-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Sort
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.Logic.Embedding.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability
import Mathlib.ModelTheory.Semantics

-- Lax710763.Transductions
section
namespace Lax710763.Transductions.Transduction
end Lax710763.Transductions.Transduction

namespace Lax710763.Transductions

open FirstOrder

universe u v u' v'

/-- The relation symbols of the color language: `k` unary predicates. -/
inductive ColorRel (k : ℕ) : ℕ → Type
  | color (i : Fin k) : ColorRel k 1

/-- The language consisting of `k` unary color predicates and nothing
else. -/
def colorLanguage (k : ℕ) : Language :=
  ⟨fun _ => Empty, ColorRel k⟩
  deriving Language.IsRelational

/-- The language `L` expanded by `k` unary color predicates. -/
abbrev withColors (L : Language.{u, v}) (k : ℕ) : Language :=
  L.sum (colorLanguage k)

/-- The color sets `colors` as a structure of the color language:
`.color i` holds of the elements of `colors i`. -/
@[implicit_reducible]
def colorStructure {M : Type*} {k : ℕ} (colors : Fin k → Set M) :
    (colorLanguage k).Structure M where
  RelMap | .color i => fun x => x 0 ∈ colors i

end Lax710763.Transductions
end

-- Lax185574.Colorings
section
namespace Lax185574.Colorings

open FirstOrder FirstOrder.Language Lax710763.Transductions

universe z

variable {V : Type z}

/-- The expansion `G⁺` of the graph `G` by the color sets `colors`. -/
@[implicit_reducible]
def expansion (G : SimpleGraph V) {c : ℕ} (colors : Fin c → Set V) :
    (withColors Language.graph c).Structure V :=
  @Language.sumStructure _ _ V G.structure (colorStructure colors)

end Lax185574.Colorings
end

-- Lax185574.Encoding
section
namespace Lax185574.Encoding

universe u

/-- An encoding of the values of `α` as lists of natural numbers. -/
class Encode (α : Type u) where
  /-- The list of numbers encoding a value. -/
  encode : α → List ℕ

export Encode (encode)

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
namespace Lax3
end Lax3

namespace Lax3.FirstOrder
end Lax3.FirstOrder

namespace Lax3.FirstOrder.FO
end Lax3.FirstOrder.FO

namespace Lax3.FirstOrder.Sat
end Lax3.FirstOrder.Sat

namespace Lax3.FirstOrder.rank
end Lax3.FirstOrder.rank

namespace Lax3.FirstOrder.FO.adj
end Lax3.FirstOrder.FO.adj

namespace Lax3.FirstOrder.FO.and
end Lax3.FirstOrder.FO.and

namespace Lax3.FirstOrder.FO.eq
end Lax3.FirstOrder.FO.eq

namespace Lax3.FirstOrder.FO.ex
end Lax3.FirstOrder.FO.ex

namespace Lax3.FirstOrder.FO.not
end Lax3.FirstOrder.FO.not
end

-- Lax185574.Encodings
section
namespace Lax185574.Encodings
end Lax185574.Encodings
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.PartialGraphs
section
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

/-- The resolved pairs `R(G) = E(G) ∪ N(G)`, the Gaifman graph of the
partial graph. -/
def resolved (G : PartialGraph V) : SimpleGraph V := G.edge ⊔ G.nonEdge

/-- `Ball^G_r(v)`: the vertices within distance `r` of `v` along
resolved pairs. -/
def ball (G : PartialGraph V) (r : ℕ) (v : V) : Set V :=
  {u | WithinDist G.resolved r v u}

end PartialGraph

/-- The relation symbols of partial graphs: edges, non-edges and one
unary symbol per color. -/
inductive Rel : ℕ → Type
  | edge : Rel 2
  | nonEdge : Rel 2
  | color (Y : ℕ) : Rel 1

/-- The language of partial graphs. -/
def language : Language :=
  ⟨fun _ => Empty, Rel⟩
  deriving Language.IsRelational

/-- A partial graph as a relational structure. -/
@[implicit_reducible]
def PartialGraph.structure (G : PartialGraph V) : language.Structure V where
  funMap f := isEmptyElim f
  RelMap
    | .edge => fun x => G.edge.Adj (x 0) (x 1)
    | .nonEdge => fun x => G.nonEdge.Adj (x 0) (x 1)
    | .color Y => fun x => G.color (x 0) = Y

end Lax185574.PartialGraphs
end

-- Lax185574.ConstructionSequences
section
namespace Lax185574.ConstructionSequences
end Lax185574.ConstructionSequences

namespace Lax185574.ConstructionSequences.Script
end Lax185574.ConstructionSequences.Script

namespace Lax185574.ConstructionSequences.Step
end Lax185574.ConstructionSequences.Step

namespace Lax185574.ConstructionSequences.Step.merge
end Lax185574.ConstructionSequences.Step.merge

namespace Lax185574.ConstructionSequences.Step.resolveNeg
end Lax185574.ConstructionSequences.Step.resolveNeg

namespace Lax185574.ConstructionSequences.Step.resolvePos
end Lax185574.ConstructionSequences.Step.resolvePos
end

-- Lax185574.FirstOrderTypes
section
namespace Lax185574.FirstOrderTypes

open FirstOrder FirstOrder.Language

universe u v w z

variable {L : Language.{u, v}}

/-- The quantifier rank of a formula: the nesting depth of its
quantifiers. -/
def quantifierRank {α : Type w} : {n : ℕ} → L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => max (quantifierRank φ) (quantifierRank ψ)
  | _, .all φ => quantifierRank φ + 1

variable {V : Type z}

section

variable [L.Structure V]

end

end Lax185574.FirstOrderTypes
end

-- Lax185574.LocalDefinability
section
namespace Lax185574.LocalDefinability

open FirstOrder FirstOrder.Language

open Lax185574.PartialGraphs Lax185574.FirstOrderTypes Lax185574.Colorings

open Lax710763.Transductions

universe u v z

variable {V : Type z}

/-- The induced partial graph `H[B]` is definable in the structure on
`V` by formulas of quantifier rank at most `q₀` with parameters from
`S`. -/
def DefinableIn {L : Language.{u, v}} [L.Structure V] (q₀ : ℕ) (S : Set V)
    (H : PartialGraph V) (B : Set V) : Prop :=
  ∀ {k : ℕ} (R : PartialGraphs.language.Relations k),
    ∃ φ : L.Formula (Fin k ⊕ S), quantifierRank φ ≤ q₀ ∧
      ∀ x : Fin k → V,
        φ.Realize (Sum.elim x Subtype.val) ↔
          (∀ i, x i ∈ B) ∧ @Structure.RelMap _ V H.structure k R x

/-- The sequence `s` is radius-`r` definable in the graph `G` with `c`
unary predicates, `s'` parameters and quantifier rank `q₀`: for every
step `t` and vertex `v`, the induced partial graph
`s[t][Ball^{s[t+1]}_r(v)]` is definable in some expansion of `G` by `c`
unary predicates, by formulas of quantifier rank at most `q₀` with at
most `s'` parameters. -/
def IsRadiusDefinable (G : SimpleGraph V) (s : List (PartialGraph V))
    (r c s' q₀ : ℕ) : Prop :=
  ∀ (t : ℕ) (ht : t + 1 < s.length) (v : V),
    ∃ (colors : Fin c → Set V) (S : Finset V), S.card ≤ s' ∧
      @DefinableIn V (withColors Language.graph c) (expansion G colors) q₀ S
        s[t] (s[t + 1].ball r v)

end Lax185574.LocalDefinability
end

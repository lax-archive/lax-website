-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Notation
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Card
import Mathlib.Data.Setoid.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability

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

/-- The type `tp_q(v̄/W)` of quantifier rank `q` of the tuple `v` over
the parameter set `W`: the formulas of quantifier rank at most `q` with
parameters from `W` that hold of `v`. -/
def rankTypeOver (q : ℕ) (W : Set V) {k : ℕ} (v : Fin k → V) :
    Set (L.Formula (Fin k ⊕ W)) :=
  {φ | quantifierRank φ ≤ q ∧ φ.Realize (Sum.elim v Subtype.val)}

/-- `Types_{k,q}(X/Y)`: the types of quantifier rank `q` over `Y` of the
`k`-tuples from `X`. -/
def typesOver (k q : ℕ) (X Y : Set V) : Set (Set (L.Formula (Fin k ⊕ Y))) :=
  rankTypeOver q Y '' {v : Fin k → V | ∀ i, v i ∈ X}

end

/-- `|Types_{k,q}(X/Y)|`: the number of types of quantifier rank `q` over
`Y` realized by `k`-tuples from `X`, in the structure `M`. -/
noncomputable def typeCountOver (M : L.Structure V) (k q : ℕ) (X Y : Set V) : ℕ :=
  (@typesOver L V M k q X Y).ncard

end Lax185574.FirstOrderTypes
end

-- Lax185574.AtomicTypes
section
namespace Lax185574.AtomicTypes.PairType
end Lax185574.AtomicTypes.PairType

namespace Lax185574.AtomicTypes.PairType.adj
end Lax185574.AtomicTypes.PairType.adj

namespace Lax185574.AtomicTypes.PairType.eq
end Lax185574.AtomicTypes.PairType.eq

namespace Lax185574.AtomicTypes.PairType.nonAdj
end Lax185574.AtomicTypes.PairType.nonAdj

namespace Lax185574.AtomicTypes

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes

universe u

variable {V : Type u}

/-- `|ATypes^G(X/Y)|`: the number of atomic types over `Y`, in the graph
`G`, of the vertices of `X`. -/
noncomputable def atomicTypeCount (G : SimpleGraph V) (X Y : Set V) : ℕ :=
  @typeCountOver Language.graph V G.structure 1 0 X Y

end Lax185574.AtomicTypes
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

/-- A graph class: a set of graphs. -/
abbrev GraphClass : Type := Set Graph

/-- The graph `G` as a mathlib `SimpleGraph` on its vertices
`0, 1, …, n - 1`, with the same adjacency. -/
def Graph.toSimpleGraph (G : Graph) : SimpleGraph (Fin G.n) where
  Adj := G.Adj
  symm := ⟨G.symm⟩
  loopless := ⟨G.loopless⟩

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

-- Lax185574.Partitions
section
namespace Lax185574.Partitions

open Lax185574.Encoding

universe z

variable {V : Type z}

/-- The partition `𝒫_S` into atomic types over `S`: vertices of `S` are
singletons, and vertices outside `S` are grouped by their neighborhood
in `S`. -/
def atomicTypes (G : SimpleGraph V) (S : Set V) : Setoid V :=
  Setoid.ker fun v => (S ∩ {v}, S ∩ G.neighborSet v)

end Lax185574.Partitions
end

-- Lax185574.Flips
section
namespace Lax185574.Flips

open Lax185574.Partitions Lax185574.GaifmanGraph

universe z

variable {V : Type z}

/-- `H` is a `𝒫`-flip of `G`: for every pair of parts `𝒫(a)`, `𝒫(b)`,
adjacency in `H` between distinct vertices of these parts either agrees
with adjacency in `G` throughout, or with non-adjacency in `G`
throughout. -/
def IsFlip (G : SimpleGraph V) (P : Setoid V) (H : SimpleGraph V) : Prop :=
  ∀ a b : V,
    (∀ x y : V, P x a → P y b → x ≠ y → (H.Adj x y ↔ G.Adj x y)) ∨
      (∀ x y : V, P x a → P y b → x ≠ y → (H.Adj x y ↔ ¬ G.Adj x y))

end Lax185574.Flips
end

-- Lax185574.DefinableFlips
section
namespace Lax185574.DefinableFlips

open Lax185574.AtomicTypes Lax185574.Flips Lax185574.Partitions

universe u

variable {V : Type u}

/-- `H` is an `s`-definable flip of `G`: an `S`-flip of `G` for some set
`S` of at most `s` vertices. -/
def IsDefinableFlip (G : SimpleGraph V) (s : ℕ) (H : SimpleGraph V) : Prop :=
  ∃ S : Finset V, S.card ≤ s ∧ IsFlip G (atomicTypes G (S : Set V)) H

end Lax185574.DefinableFlips
end

-- Lax185574.GraphBalls
section
namespace Lax185574.GraphBalls

open Lax185574.GaifmanGraph

universe u

variable {V : Type u}

/-- `Ball^G_r[C]`: the vertices within distance `r` of some vertex of
`C`. -/
def graphBall (G : SimpleGraph V) (r : ℕ) (C : Set V) : Set V :=
  {w | ∃ c ∈ C, WithinDist G r c w}

end Lax185574.GraphBalls
end

-- Lax185574.MonadicDependence
section
namespace Lax185574.MonadicDependence

open Lax185574.Graphs Lax185574.FirstOrderLogic

/-- The class `C` transduces the class of all graphs: some formula
`ψ(x₀, x₁)` with `k` colors defines every graph `H` on the image of an
injective map `f` into some `k`-colored graph `G ∈ C`. -/
def TransducesAllGraphs (C : GraphClass) : Prop :=
  ∃ (k : ℕ) (ψ : Formula (Fin k) 2),
    ∀ H : Graph, ∃ G ∈ C, ∃ (col : Fin k → Set (Fin G.n)) (f : Fin H.n ↪ Fin G.n),
      ∀ u v : Fin H.n, u ≠ v → (H.Adj u v ↔ ψ.Holds G col ![f u, f v])

/-- A graph class is monadically dependent if it does not transduce the
class of all graphs. -/
def MonadicallyDependent (C : GraphClass) : Prop :=
  ¬ TransducesAllGraphs C

end Lax185574.MonadicDependence
end

-- Lax185574.BallTypes
section
namespace Lax185574.BallTypes

open Lax185574.Graphs Lax185574.MonadicDependence

open Lax185574.AtomicTypes Lax185574.DefinableFlips Lax185574.GraphBalls

/-- **Few types in balls.** Every finite set `A` has a polynomial-size
superset `A*` such that, in every `s`-definable flip `H`, each ball of
radius `r` that avoids `A*` realizes at most `t` atomic types over `A`
in `H`. -/
axiom ball_types (C : GraphClass) (hC : MonadicallyDependent C) (r s : ℕ) :
    ∃ k t a : ℕ, ∀ G ∈ C, ∀ A : Finset (Fin G.n), ∃ Astar ⊇ A,
      Astar.card ≤ a * (A.card + 1) ^ k ∧
      ∀ H : SimpleGraph (Fin G.n), IsDefinableFlip G.toSimpleGraph s H → ∀ v : Fin G.n,
        Disjoint (graphBall H r {v}) (Astar : Set (Fin G.n)) →
          atomicTypeCount H (graphBall H r {v}) (A : Set (Fin G.n)) ≤ t

end Lax185574.BallTypes
end

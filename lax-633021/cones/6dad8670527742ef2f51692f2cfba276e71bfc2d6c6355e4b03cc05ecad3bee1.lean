-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.NthRootLemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.GetD
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation

/-- The coordinate sets of the level-`r` relaxation. -/
abbrev Coordinate (n r : ℕ) := {A : Finset (Fin n) // A.card ≤ r + 2}

/-- A vector with precisely the coordinates used by the relaxation. -/
abbrev MomentVector (n r : ℕ) := Coordinate n r → ℝ

/-- Read a coordinate, returning zero outside the truncated coordinate domain. -/
def value {n r : ℕ} (y : MomentVector n r) (A : Finset (Fin n)) : ℝ :=
  if h : A.card ≤ r + 2 then y ⟨A, h⟩ else 0

/-- The indicator encoding of a vertex set. -/
def indicator {n : ℕ} (r : ℕ) (I : Finset (Fin n)) : MomentVector n r :=
  fun A => if A.val ⊆ I then 1 else 0

end Lax633021.LinearRelaxation
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

def child (i : Fin m) (a : Q) (S : SetOfVertices n) : Prop :=
  S ⊆ B.part i ∧ ∀ f ∈ B.tests, ∀ c, f (a + c) → f (B.state i S + c)

def compatible (a : Fin m → Q) : Prop :=
  (∀ i, a i ∈ B.refs) ∧ B.accepts (∑ i, a i)

end Lax633021.ComponentTable
end

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth

/-- A tree decomposition of a simple graph: a finite tree of nodes with a bag
of graph vertices at each node, such that the bags cover every vertex and
every edge, and the nodes whose bags contain any fixed vertex induce a
connected subgraph of the tree. -/
structure TreeDecomposition {V : Type} (G : SimpleGraph V) where
  /-- The node type of the decomposition tree. -/
  Node : Type
  /-- The decomposition tree is finite. -/
  [nodeFintype : Fintype Node]
  /-- The graph on the decomposition nodes. -/
  tree : SimpleGraph Node
  /-- The node graph is a tree. -/
  isTree : tree.IsTree
  /-- The bag assigned to each decomposition node. -/
  bag : Node → Finset V
  /-- Every graph vertex appears in at least one bag. -/
  vertex_mem_bag : ∀ v : V, ∃ i : Node, v ∈ bag i
  /-- Every graph edge has both endpoints together in at least one bag. -/
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v → ∃ i : Node, u ∈ bag i ∧ v ∈ bag i
  /-- For each graph vertex, the nodes whose bags contain it induce a
  connected subgraph of the tree. -/
  bag_indices_connected :
    ∀ v : V, (tree.induce {i : Node | v ∈ bag i}).Connected

/-- `G` has a tree decomposition all of whose bags have at most `w + 1`
vertices. -/
def HasTreewidthAtMost {V : Type} (G : SimpleGraph V) (w : ℕ) : Prop :=
  ∃ D : TreeDecomposition G, ∀ i, (D.bag i).card ≤ w + 1

end Lax228581.Treewidth
end

-- Lax633021.CMSO
section
namespace Lax633021.CMSO

/-- The indices count the individual and set variables in scope. -/
inductive Formula : ℕ → ℕ → Type
  | equal {n k} (x y : Fin n) : Formula n k
  | vertex {n k} (x : Fin n) : Formula n k
  | incident {n k} (x e : Fin n) : Formula n k
  | mem {n k} (x : Fin n) (X : Fin k) : Formula n k
  | count {n k} (X : Fin k) (m : ℕ) (i : Fin (m + 1)) : Formula n k
  | neg {n k} (φ : Formula n k) : Formula n k
  | conj {n k} (φ ψ : Formula n k) : Formula n k
  | ex {n k} (φ : Formula (n + 1) k) : Formula n k
  | exSet {n k} (φ : Formula n (k + 1)) : Formula n k

abbrev Sentence := Formula 0 0

variable {V : Type} (G : SimpleGraph V)

abbrev Element := V ⊕ ↥G.edgeSet

def incidence : Element G → Element G → Prop
  | .inl v, .inr e => v ∈ e.val
  | _, _ => False

/-- A quantifier binds variable 0. A counting atom stores the modulus minus 1. -/
def eval {n k : ℕ} (φ : Formula n k) (x : Fin n → Element G)
    (X : Fin k → Set (Element G)) : Prop :=
  match φ with
  | .equal i j => x i = x j
  | .vertex i => ∃ v : V, x i = Sum.inl v
  | .incident i j => incidence G (x i) (x j)
  | .mem i j => x i ∈ X j
  | .count j m i => (X j).ncard % (m + 1) = i.val
  | .neg ψ => ¬ eval ψ x X
  | .conj ψ χ => eval ψ x X ∧ eval χ x X
  | .ex ψ => ∃ v, eval ψ (Fin.cons v x) X
  | .exSet ψ => ∃ S, eval ψ x (Fin.cons S X)

def Models (φ : Sentence) : Prop := eval G φ Fin.elim0 Fin.elim0

/-- Closure is required of the sentence itself, before the treewidth test. -/
def AdditiveHereditary (φ : Sentence) : Prop :=
  (∀ {U V : Type} [Finite U] [Finite V] (H : SimpleGraph U) (G : SimpleGraph V),
    Nonempty (H ↪g G) → Models G φ → Models H φ) ∧
  (∀ {U V : Type} [Finite U] [Finite V] (G : SimpleGraph U) (H : SimpleGraph V),
    Models G φ → Models H φ → Models (G ⊕g H) φ)

end Lax633021.CMSO
end

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem
end Lax213208.OptimizationProblem
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

/-- Every graph that embeds as an induced subgraph of a member also belongs. -/
def IsHereditary (C : GraphClass) : Prop :=
  ∀ (m n : ℕ) (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)),
    G ∈ C n → Nonempty (H ↪g G) → H ∈ C m

end Lax633021.GraphClasses
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A finite graph with rational vertex weights. -/
structure Instance where
  order : ℕ
  graph : SimpleGraph (Fin order)
  weights : Fin order → ℚ

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

/-- An independent set that achieves the requested multiplicative guarantee. -/
def IsApproximation {n : ℕ} (G : SimpleGraph (Fin n)) (w : Fin n → ℚ)
    (ε : ℚ) (I : Finset (Fin n)) : Prop :=
  G.IsIndepSet (I : Set (Fin n)) ∧
    ∀ J : Finset (Fin n), G.IsIndepSet (J : Set (Fin n)) →
      (1 - ε) * weight w J ≤ weight w I

end Lax633021.WeightedIndependentSet
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph

open Lax633021 Lax633021.GraphClasses Lax633021.WeightedIndependentSet

open Lax228581.Treewidth Lax213208.OptimizationProblem CMSO

def Allowed (r : ℕ) (φ : Sentence) (x : Instance) (S : Finset (Fin x.order)) : Prop :=
  let H := x.graph.induce (S : Set (Fin x.order))
  HasTreewidthAtMost H r ∧ Models H φ

def instancesOn (C : GraphClass) : Set Instance :=
  {x | x.graph ∈ C x.order ∧ ∀ v, 0 ≤ x.weights v}

end Lax633021.InducedSubgraph
end

-- Lax633021.PositiveSupport
section
namespace Lax633021.PositiveSupport

open CMSO InducedSubgraph ComponentTable Lax633021.WeightedIndependentSet

def support {n : ℕ} (w : Fin n → ℕ) := Finset.univ.filter fun v => 0 < w v

def interior (r : ℕ) (φ : Sentence) (x : Instance) (w : Fin x.order → ℕ)
    (S : SetOfVertices x.order) := S ⊆ support w ∧ Allowed r φ x S

end Lax633021.PositiveSupport
end

-- Lax213208.AlgorithmInput
section
namespace Lax213208.AlgorithmInput
end Lax213208.AlgorithmInput
end

-- Lax213208.Programs
section
namespace Lax213208.Programs
end Lax213208.Programs
end

-- Lax213208.RunningTime
section
namespace Lax213208.RunningTime
end Lax213208.RunningTime
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators

open GraphClasses

/-- Each component after deleting `S` contains at most two thirds of the vertices. -/
def IsBalancedSeparator {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) : Prop :=
  ∀ K : (G.induce (↑S : Set (Fin n))ᶜ).ConnectedComponent,
    3 * K.supp.ncard ≤ 2 * n

/-- A uniform separator bound sublinear in the number of edges. -/
def HasStronglyEdgeSublinearSeparators (C : GraphClass) : Prop :=
  ∃ (b c : ℝ), 0 ≤ b ∧ b < 1 ∧ 0 < c ∧
    ∀ (n : ℕ) (G : SimpleGraph (Fin n)), G ∈ C n →
      ∃ S : Finset (Fin n), IsBalancedSeparator G S ∧
        (S.card : ℝ) ≤ c * Real.rpow ((G.edgeSet.ncard : ℝ) + 1) b

end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.RecursionDepth
section
namespace Lax633021.RecursionDepth

open WeightedIndependentSet (IsApproximation)

/-- Number of balanced reductions needed to reach order at most one. -/
def depth (n : ℕ) : ℕ :=
  if n ≤ 1 then 0 else 1 + depth (2 * n / 3)
termination_by n
decreasing_by omega

end Lax633021.RecursionDepth
end

-- Lax633021.WeightRounding
section
namespace Lax633021.WeightRounding

/-- The maximum of the vertex weights and zero. -/
def maximumWeight {n : ℕ} (w : Fin n → ℚ) : ℚ :=
  (insert 0 (Finset.univ.image w)).max' (Finset.insert_nonempty _ _)

/-- The weight unit used by the reduction. -/
def scale {n : ℕ} (w : Fin n → ℚ) (ε : ℚ) : ℚ :=
  ε * maximumWeight w / (2 * n)

/-- Multiplicities at a specified positive weight unit. -/
def roundedCopies {n : ℕ} (w : Fin n → ℚ) (τ : ℚ) : Fin n → ℕ :=
  fun v => ⌊w v / τ⌋₊

/-- The multiplicities chosen for the requested accuracy. -/
def copies {n : ℕ} (w : Fin n → ℚ) (ε : ℚ) : Fin n → ℕ :=
  roundedCopies w (scale w ε)

end Lax633021.WeightRounding
end

-- Lax633021.Entropy
section
namespace Lax633021
end Lax633021
end

-- Lax633021.RoundedTargets
section
namespace Lax633021.RoundedTargets

open CMSO InducedSubgraph Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.RunningTime

def accuracy (k : ℕ) : ℚ := 1 / (k + 1 : ℚ)

end Lax633021.RoundedTargets
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts

open ComponentTable Lax633021.LinearRelaxation

variable {n : ℕ}

noncomputable def hull (w : Fin n → ℕ) (ok : SetOfVertices n → Prop) (k l : ℕ) :=
  convexHull ℝ {z | ∃ J, ok J ∧ mass w J = k ∧ z = indicator l J}

noncomputable def score (w : Fin n → ℕ) (W A : SetOfVertices n)
    {l : ℕ} (z : MomentVector n l) :=
  ∑ v ∈ W, (w v : ℝ) * value z (insert v A)

end Lax633021.WeightedCuts
end

-- Lax633021.HeavyVertices
section
namespace Lax633021.HeavyVertices

open ComponentTable WeightedCuts Lax633021.LinearRelaxation

variable {n l : ℕ}

structure Query (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n)
    (y : MomentVector n l) : Prop where
  target : 0 < k
  positive : 0 < β
  level : β ≤ l
  lights : L ⊆ U
  heavy : ∀ v ∈ U \ L, k < β * w v
  base : value y ∅ = 1
  nonneg : ∀ A, A ⊆ U → A.card ≤ l + 2 → 0 ≤ value y A
  mono : ∀ A, A ⊆ U → A.card ≤ l + 1 → ∀ v ∈ U, value y (insert v A) ≤ value y A
  total : ∀ A, A ⊆ U → A.card ≤ l + 1 → score w U A y = (k : ℝ) * value y A

def Candidate (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop := T ⊆ U \ L ∧ T.card ≤ β ∧ 0 < value y T

def Saturated (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop :=
  Candidate β U L y T ∧ ∀ v ∈ (U \ L) \ T, value y (insert v T) = 0

end Lax633021.HeavyVertices
end

-- Lax633021.TableRows
section
namespace Lax633021.TableRows

open ComponentTable

open scoped Classical

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q] [Fintype Q]
    {P : SetOfVertices n → Prop} (B : Table n m Q P) (u : Fin m → Q → ℕ)

noncomputable def start (q : Q) : WithBot ℕ := if q = 0 then 0 else ⊥

noncomputable def advance (i : Fin m) (f : Q → WithBot ℕ) (q : Q) : WithBot ℕ :=
  ((Finset.univ ×ˢ B.refs).filter fun p : Q × Q => p.1 + p.2 = q).sup
    fun p => f p.1 + ↑(u i p.2)

inductive Rows : Finset (Fin m) → (Q → WithBot ℕ) → Prop
  | base : Rows ∅ start
  | step {I f} (i : Fin m) (fresh : i ∉ I) (prev : Rows I f) :
      Rows (insert i I) (advance B u i f)

/-- The stored backpointers yield a compatible sequence meeting the final row. -/
def Winner (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∃ f, Rows B u Finset.univ f ∧
    ∀ q, B.accepts q → f q ≤ ↑(∑ i, u i (a i))

end Lax633021.TableRows
end

-- Lax633021.TargetSearch
section
namespace Lax633021.TargetSearch

/-- Try positive targets in decreasing order, falling back to the empty set. -/
def search {n : ℕ} (attempt : ℕ → Option (Finset (Fin n))) :
    ℕ → Finset (Fin n) × ℕ
  | 0 => (∅, 0)
  | k + 1 => match attempt (k + 1) with
    | some I => (I, k + 1)
    | none => search attempt k

end Lax633021.TargetSearch
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace

open ComponentTable WeightedCuts Lax633021.LinearRelaxation Lax633021.TargetSearch

variable {n : ℕ}

abbrev Family (n : ℕ) := SetOfVertices n → Prop

def Downward (P : Family n) := ∀ S J, S ⊆ J → P J → P S

abbrev Execution (n : ℕ) := Family n → SetOfVertices n → ℕ → Prop

/-- The table is formed by solving each child for each reference. -/
def Built (run : Execution n) (P : Family n) (T W S : SetOfVertices n) (u : ℕ) : Prop :=
  ∃ (m : ℕ) (Q : Type) (_ : AddCommMonoid Q) (_ : Fintype Q) (B : Table n m Q P)
      (X : Fin m → Q → SetOfVertices n) (b : Fin m → Q → ℕ) (a : Fin m → Q),
    (∀ i, ∀ q ∈ B.refs, run (child B i q) (X i q) (b i q)) ∧
    P B.heavy ∧ TableRows.Winner B b a ∧ T = B.heavy ∧ W = join B.part ∧
    S = B.heavy ∪ join (fun i => X i (a i)) ∧ u = ∑ i, b i (a i)

/-- Early return with heavy vertices, or a successful component test. -/
def Hit (w : Fin n → ℕ) (δ : ℚ) (run : Execution n) (P : Family n)
    (k : ℕ) (S : SetOfVertices n) : Prop :=
  (P S ∧ (1 - δ) * (k : ℚ) ≤ mass w S) ∨
    ∃ (T W : SetOfVertices n) (u l : ℕ) (A : SetOfVertices n) (y : MomentVector n l),
      Built run P T W S u ∧ 0 < value y A ∧
      score w W A y ≤ (u : ℝ) * value y A ∧
      ∃ β U L Z, HeavyVertices.Query w k β U L y ∧ HeavyVertices.Saturated β U L y T ∧
        T ⊆ A ∧ A ⊆ U ∧ A.card ≤ l + 1 ∧ Z ⊆ L ∧ W = L \ Z ∧
        score w Z A y ≤ δ * ((k : ℝ) - mass w T) * value y A

/-- The final region after the explicit constraints and heavy-set cuts.
Every point still in this region is excluded by a recorded component cut. -/
def Miss (w : Fin n → ℕ) (run : Execution n) (P : Family n) (k : ℕ) : Prop :=
  ∃ (l : ℕ) (region : Set (MomentVector n l)), hull w P k l ⊆ region ∧
    ∀ y ∈ region, ∃ T W S u A, Built run P T W S u ∧ T ⊆ A ∧ A.card ≤ l + 1 ∧
      (u : ℝ) * value y A < score w W A y

def Run (w : Fin n → ℕ) (δ : ℚ) : ℕ → Execution n
  | 0 => fun P S u => P S ∧ u = mass w S ∧ ∀ J, P J → mass w J ≤ u
  | h + 1 => fun P S u =>
    Downward P ∧ P ∅ ∧ ∃ attempt : ℕ → Option (SetOfVertices n),
      (∀ k, 0 < k → k ≤ mass w Finset.univ →
        match attempt k with
        | some X => Hit w δ (Run w δ h) P k X
        | none => Miss w (Run w δ h) P k) ∧
      search attempt (mass w Finset.univ) = (S, u)

end Lax633021.WeightedTrace
end

-- Lax633021.WeightedMachine
section
namespace Lax633021.WeightedMachine

open CMSO InducedSubgraph RoundedTargets PositiveSupport WeightedTrace

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.OptimizationProblem

def Recorded (r : ℕ) (φ : Sentence) (x : Instance) (k : ℕ) : Option Solution → Prop
  | none => ¬ Allowed r φ x ∅
  | some y =>
    let w := copies x.weights (accuracy k)
    let levels := max 1 (depth x.order)
    let δ := accuracy k / (2 * levels)
    ∃ S u, y = ⟨x.order, S⟩ ∧ Run w δ levels (interior r φ x w) S u

end Lax633021.WeightedMachine
end

-- Lax633021.BufferedEllipsoid
section
namespace Lax633021
end Lax633021
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch
end Lax633021.ExactSearch
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces
end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

end Lax633021.BoundaryTables
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables
end Lax633021.GraphTables
end

-- Lax633021.ConnectedBags
section
namespace Lax633021
end Lax633021
end

-- Lax633021.EdgeDeletionWidth
section
namespace Lax633021
end Lax633021
end

-- Lax633021.VertexSplitting
section
namespace Lax633021
end Lax633021
end

-- Lax633021.SourceGraphs
section
namespace Lax633021
end Lax633021
end

-- Lax633021.WidthGrowth
section
namespace Lax633021
end Lax633021
end

-- Lax633021.RealSeparators
section
namespace Lax633021.RealSeparators
end Lax633021.RealSeparators
end

-- Lax633021.WeightedOracle
section
namespace Lax633021.WeightedOracle
end Lax633021.WeightedOracle
end

-- Lax633021.WeightedSearch
section
namespace Lax633021.WeightedSearch
end Lax633021.WeightedSearch
end

-- Lax633021.WeightedRecursion
section
namespace Lax633021.WeightedRecursion

open ComponentTable WeightedTrace GraphTables BoundaryTables CMSO WeightedOracle

open WeightedSearch ExactSearch RealSeparators InducedSubgraph WeightedMachine

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.RecursionDepth

variable {n : ℕ}

axiom root (r : ℕ) (φ : Sentence) (hφ : AdditiveHereditary φ)
    (C : GraphClass) (hereditary : IsHereditary C)
    (separators : HasStronglyEdgeSublinearSeparators C)
    (k : ℕ) (x : Instance) (member : x ∈ instancesOn C) :
    ∃ y, Recorded r φ x k y

end Lax633021.WeightedRecursion
end

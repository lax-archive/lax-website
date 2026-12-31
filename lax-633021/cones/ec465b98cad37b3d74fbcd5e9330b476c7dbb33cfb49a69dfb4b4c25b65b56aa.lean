-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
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
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax560851.StructuralPresentation
section
namespace Lax560851.StructuralPresentation

universe u

/-- The universal shape of structurally finite data. -/
inductive Raw where
  | nat : Nat → Raw
  | pair : Raw → Raw → Raw
  deriving DecidableEq

namespace Raw

end Raw

/-- An encoder into the universal shape and a partial inverse. -/
structure Presentation (α : Type u) where
  toRaw : α → Raw
  fromRaw : Raw → Option α

/-- Package an injective structural map as a low-level presentation by
choosing a preimage on its range. This construction certifies no complexity
or constructor-structurality property of the supplied map. -/
noncomputable def presentationOf {α : Type u} (f : α → Raw) : Presentation α := by
  classical
  exact {
    toRaw := f
    fromRaw := fun raw =>
      if h : ∃ x, f x = raw then some (Classical.choose h) else none
  }

namespace Presentation

/-- Distinct values have distinct structural representations. -/
def Faithful {α : Type u} (P : Presentation α) : Prop :=
  Function.Injective P.toRaw

end Presentation

end Lax560851.StructuralPresentation
end

-- Lax560851.WordArena
section
namespace Lax560851.WordArena
end Lax560851.WordArena
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

/-- The bit-size of a finite list of natural numbers. -/
def bitSize (x : List ℕ) : ℕ :=
  (encode x).length

end Lax759944.BinaryWordEncoding
end

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem

open scoped NNReal

open Lax560851.StructuralPresentation Lax560851.WordArena

open Lax759944.BinaryWordEncoding

inductive Direction
  | minimize
  | maximize

structure Problem (Instance Solution : Type*) where
  direction : Direction
  feasible : Instance → Solution → Prop
  value : Instance → Solution → ℝ≥0
  input : Presentation Instance
  output : Solution → List ℕ
  input_faithful : input.Faithful
  output_injective : Function.Injective output

variable {Instance Solution : Type*}

end Lax213208.OptimizationProblem
end

-- Lax213208.Approximation
section
namespace Lax213208.Approximation

open OptimizationProblem

variable {Instance Solution : Type*}

def IsApproximation (problem : Problem Instance Solution)
    (r : ℝ) (x : Instance) (y : Solution) : Prop :=
  1 ≤ r ∧ problem.feasible x y ∧ ∀ z, problem.feasible x z →
    match problem.direction with
    | .minimize => (problem.value x y : ℝ) ≤ r * problem.value x z
    | .maximize => (problem.value x z : ℝ) ≤ r * problem.value x y

end Lax213208.Approximation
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

def link (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    P.V ⊕ W → P.V ⊕ W → Prop
  | .inl x, .inl y => P.graph.Adj x y
  | .inr x, .inr y => H.Adj x y
  | .inl x, .inr y | .inr y, .inl x => ∃ i, P.label i = x ∧ edges i y

def extend (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    SimpleGraph (P.V ⊕ W) where
  Adj := link P H edges
  symm := ⟨fun
    | .inl _, .inl _, a => SimpleGraph.Adj.symm a
    | .inr _, .inr _, a => SimpleGraph.Adj.symm a
    | .inl _, .inr _, a | .inr _, .inl _, a => a⟩
  loopless := ⟨fun
    | .inl x => P.graph.loopless.irrefl x
    | .inr x => H.loopless.irrefl x⟩

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces

open CMSO BoundaryPieces Lax228581.Treewidth

def Accept (r : ℕ) (φ : Sentence) {V : Type} (G : SimpleGraph V) : Prop :=
  HasTreewidthAtMost G r ∧ Models G φ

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

def merge (A D : Context b) : Context b :=
  ⟨A.V ⊕ D.V,A.graph ⊕g D.graph,fun i => Sum.elim (A.edges i) (D.edges i)⟩

def base (B : SimpleGraph (Fin b)) : Piece b :=
  ⟨Fin b,B,Function.Embedding.refl _⟩

def plug (B : SimpleGraph (Fin b)) (C : Context b) : Piece b where
  V := Fin b ⊕ C.V
  graph := extend (base B) C.graph C.edges
  label := ⟨Sum.inl,Sum.inl_injective⟩

def Holds (r : ℕ) (φ : Sentence) (B : SimpleGraph (Fin b)) (C : Context b) :=
  Accept r φ (plug B C).graph

def Replaces (r : ℕ) (φ : Sentence) (B : SimpleGraph (Fin b)) (A D : Context b) :=
  ∀ C, Holds r φ B (merge D C) → Holds r φ B (merge A C)

end Lax633021.BoundaryTables
end

-- Lax633021.LinearRelaxation
section
namespace Lax633021
end Lax633021
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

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

end Lax633021.ComponentTable
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables

open ComponentTable BoundaryTables CMSO

variable {n : ℕ}

noncomputable def port (B : SetOfVertices n) (i : Fin B.card) : Fin n :=
  (B.orderIsoOfFin rfl i).val

noncomputable def piece (G : SimpleGraph (Fin n)) (B X : SetOfVertices n) : Context B.card :=
  ⟨↥X,G.induce (X : Set (Fin n)),fun i v => G.Adj (port B i) v.val⟩

end Lax633021.GraphTables
end

-- Lax633021.ShallowSets
section
namespace Lax633021.ShallowSets
end Lax633021.ShallowSets
end

-- Lax633021.BoundaryLabels
section
namespace Lax633021.BoundaryLabels

open GraphTables BoundaryTables ComponentTable CMSO LinearPieces ShallowSets

variable {n : ℕ}

abbrev Plan (n : ℕ) := List (SetOfVertices n)

abbrev Label (n : ℕ) := List (Plan n)

def span : Plan n → SetOfVertices n
  | [] => ∅
  | D :: A => D ∪ span A

def absorbs (r : ℕ) (φ : Sentence) (G : SimpleGraph (Fin n))
    (B X Y : SetOfVertices n) :=
  Replaces r φ (G.comap (port B)) (merge (piece G B X) (piece G B Y)) (piece G B X)

def Valid (r : ℕ) (φ : Sentence) (G : SimpleGraph (Fin n)) (v : Fin n) :
    SetOfVertices n → Plan n → Label n → Prop
  | _, _, [] => False
  | _, _, [] :: _ => False
  | B, F, (D :: A) :: L =>
    (D :: A = F ∨ absorbs r φ G B (span F) (D ∪ span A)) ∧
    Disjoint B (D ∪ span A) ∧ Disjoint D (span A) ∧
    ((L = [] ∧ v ∈ D) ∨ Valid r φ G v (B ∪ D) A L)

def agree (L M : Label n) := L <+: M ∨ M <+: L

def Small (h b : ℕ) (L : Label n) :=
  L.length ≤ h ∧ ∀ F ∈ L, F.length ≤ h ∧ ∀ D ∈ F, D.card ≤ b

def step (c b : ℕ) := b + (2^((c*b+b+1)^2) + 1)

def limit (c : ℕ) : ℕ → ℕ → ℕ
  | 0, b => b
  | h+1, b => limit c h (step c b)

end Lax633021.BoundaryLabels
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

end Lax633021.GraphClasses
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

-- Lax633021.Entropy
section
namespace Lax633021
end Lax633021
end

-- Lax633021.VertexSplitting
section
namespace Lax633021
end Lax633021
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators
end Lax633021.EdgeSublinearSeparators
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

-- Lax633021.ConflictClasses
section
namespace Lax633021.ConflictClasses

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

variable {m n : ℕ}

structure Projects (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)) (r : ℕ)
    (f : Fin m → Fin n) (P : Fin m → Finset (Fin n)) : Prop where
  size : ∀ x, (P x).card ≤ r
  clique : ∀ x y, x ≠ y → f x = f y → H.Adj x y
  host : ∀ x y, H.Adj x y → f x = f y ∨ G.Adj (f x) (f y)
  exception : ∀ x y, G.Adj (f x) (f y) → H.Adj x y ∨ f y ∈ P x ∨ f x ∈ P y

def choices (C : GraphClass) (r : ℕ) : GraphClass := fun _ H =>
  ∃ n, ∃ G ∈ C n, ∃ f P, Projects H G r f P

end Lax633021.ConflictClasses
end

-- Lax560851.StructuralCombinators
section
namespace Lax560851.StructuralCombinators

open Lax560851.StructuralPresentation

open Lax560851.StructuralPresentation.Presentation

universe u v

namespace Raw

end Raw

/-- Structural presentation of natural numbers. -/
def nat : Presentation Nat where
  toRaw := .nat
  fromRaw
    | .nat n => some n
    | _ => none

/-- Universal structural representation of a list. -/
def listToRaw {α : Type u} (P : Presentation α) : List α → StructuralPresentation.Raw
  | [] => .nat 0
  | x :: xs => .pair (P.toRaw x) (listToRaw P xs)

end Lax560851.StructuralCombinators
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

-- Lax633021.IndependentSetEncoding
section
namespace Lax633021.IndependentSetEncoding

open WeightedIndependentSet

open Lax560851.StructuralPresentation Lax560851.StructuralCombinators

open Lax759944.BinaryWordEncoding (bitSize)

open scoped Classical

/-- Canonical sign, absolute numerator, and denominator of a rational. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

/-- The length-`n` membership vector of the selected independent set. -/
def encodeOutput {n : ℕ} (I : Finset (Fin n)) : List ℕ :=
  List.ofFn fun v => if v ∈ I then 1 else 0

/-- Canonical graph-and-weight packet, without the accuracy parameter. -/
noncomputable abbrev encodeInstance {n : ℕ} (G : SimpleGraph (Fin n))
    (w : Fin n → ℚ) : List ℕ :=
  [n] ++ (List.ofFn fun u => List.ofFn fun v =>
    if G.Adj u v then 1 else 0).flatten ++
    (List.ofFn w).flatMap encodeRational

/-- Equal-length blocks can be separated without interpreting their contents. -/
private theorem blocks_injective {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (injective : Function.Injective f) :
    ∀ xs ys : List α, xs.length = ys.length → xs.flatMap f = ys.flatMap f → xs = ys
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => nomatch h
  | _ :: _, [], h, _ => nomatch h
  | x :: xs, y :: ys, hlength, h =>
      let fields := List.append_inj h ((length x).trans (length y).symm)
      congrArg₂ List.cons (injective fields.1)
        (blocks_injective f k length injective xs ys (Nat.succ.inj hlength) fields.2)

private theorem blocks_length {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (xs : List α) :
    (xs.flatMap f).length = xs.length * k :=
  calc
    (xs.flatMap f).length = (xs.map fun a => (f a).length).sum := List.length_flatMap
    _ = (xs.map fun _ => k).sum := congrArg (fun g => (xs.map g).sum) (funext length)
    _ = (List.replicate xs.length k).sum := congrArg List.sum List.map_const
    _ = xs.length * k := List.sum_replicate _ _

private theorem flag_injective (p q : Prop) [Decidable p] [Decidable q]
    (h : (if p then 1 else 0 : ℕ) = if q then 1 else 0) : p ↔ q :=
  ⟨fun hp => not_not.mp (fun hq => Nat.one_ne_zero
      ((if_pos hp).symm.trans (h.trans (if_neg hq)))),
   fun hq => not_not.mp (fun hp => Nat.one_ne_zero
      ((if_pos hq).symm.trans (h.symm.trans (if_neg hp))))⟩

private theorem signed_integer_injective : ∀ a b : ℤ,
    (if a < 0 then 1 else 0 : ℕ) = (if b < 0 then 1 else 0) →
    a.natAbs = b.natAbs → a = b
  | .ofNat _, .ofNat _, _, habs => congrArg Int.ofNat habs
  | .negSucc _, .negSucc _, _, habs => congrArg Int.negSucc (Nat.succ.inj habs)
  | .ofNat a, .negSucc b, hsign, _ => False.elim (Nat.zero_ne_one
      ((if_neg (not_lt.mpr (Int.natCast_nonneg a))).symm.trans
        (hsign.trans (if_pos (Int.negSucc_lt_zero b)))))
  | .negSucc a, .ofNat b, hsign, _ => False.elim (Nat.one_ne_zero
      ((if_pos (Int.negSucc_lt_zero a)).symm.trans
        (hsign.trans (if_neg (not_lt.mpr (Int.natCast_nonneg b))))))

private theorem rational_injective : Function.Injective encodeRational :=
  fun a b h =>
    let fields := List.cons.inj h
    let rest := List.cons.inj fields.2
    Rat.ext (signed_integer_injective a.num b.num fields.1 rest.1)
      (List.cons.inj rest.2).1

private theorem matrix_blocks {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u v => if G.Adj u v then 1 else 0).flatMap List.ofFn :=
  (congrArg List.flatten (List.map_ofFn (f := fun (u v : Fin n) => (if G.Adj u v then 1 else 0 : ℕ))
    (g := fun f : Fin n → ℕ => List.ofFn f))).symm

private theorem matrix_length {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten.length = n*n :=
  (congrArg List.length (matrix_blocks G)).trans
    ((blocks_length List.ofFn n (fun _ => List.length_ofFn) _).trans
      (congrArg (· * n) List.length_ofFn))

private theorem matrix_injective {n : ℕ} (G H : SimpleGraph (Fin n))
    (h : (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u => List.ofFn fun v => if H.Adj u v then 1 else 0).flatten) : G = H :=
  let rows := blocks_injective List.ofFn n (fun _ => List.length_ofFn)
    List.ofFn_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm)
    ((matrix_blocks G).symm.trans (h.trans (matrix_blocks H)))
  SimpleGraph.ext (funext fun u => funext fun v => propext
    (flag_injective _ _ (congrFun (congrFun (List.ofFn_injective rows) u) v)))

private theorem weights_injective {n : ℕ} (w z : Fin n → ℚ)
    (h : (List.ofFn w).flatMap encodeRational = (List.ofFn z).flatMap encodeRational) : w = z :=
  List.ofFn_injective (blocks_injective encodeRational 3 (fun _ => rfl)
    rational_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm) h)

/-- The canonical packet determines all three mathematical instance fields. -/
private theorem encodeInstance_injective : Function.Injective
    (fun x : Instance => encodeInstance x.graph x.weights) :=
  fun x y h =>
    let order : x.order = y.order := (List.cons.inj h).1
    match x, y, order, h with
    | ⟨n,G,w⟩, ⟨_,H,z⟩, rfl, h =>
      let fields := List.append_inj (List.cons.inj h).2
        ((matrix_length G).trans (matrix_length H).symm)
      congrArg₂ (Instance.mk n) (matrix_injective G H fields.1) (weights_injective w z fields.2)

private theorem list_injective :
    ∀ xs ys : List ℕ, listToRaw nat xs = listToRaw nat ys → xs = ys
  | [], [], _ => rfl
  | [], _ :: _, h => nomatch h
  | _ :: _, [], h => nomatch h
  | _ :: xs, _ :: ys, h =>
      let fields := Lax560851.StructuralPresentation.Raw.pair.inj h
      congrArg₂ List.cons (Lax560851.StructuralPresentation.Raw.nat.inj fields.1)
        (list_injective xs ys fields.2)

/-- The standard structural-list representation of a weighted graph. -/
noncomputable def input : Presentation Instance :=
  presentationOf (fun x => listToRaw nat (encodeInstance x.graph x.weights))

/-- Distinct mathematical instances have distinct structural representations. -/
theorem input_faithful : input.Faithful :=
  fun _ _ h => encodeInstance_injective (list_injective _ _ h)

/-- A solution is written as its membership vector. -/
def output (s : Solution) : List ℕ := encodeOutput s.2

/-- The vector's length and entries determine its ambient set and vertices. -/
theorem output_injective : Function.Injective output :=
  fun ⟨n,_I⟩ ⟨m,J⟩ h =>
    let order : n = m := List.length_ofFn.symm.trans
      ((congrArg List.length h).trans List.length_ofFn)
    match m, order, J, h with
    | _, rfl, _J, h =>
      congrArg (Sigma.mk n) (Finset.ext (fun v => flag_injective _ _
        (congrFun (List.ofFn_injective h) v)))

end Lax633021.IndependentSetEncoding
end

-- Lax633021.MaxWeightIndependentSet
section
namespace Lax633021

open GraphClasses WeightedIndependentSet

open Lax213208.OptimizationProblem

namespace MaxWeightIndependentSet

/-- A feasible solution is an independent set of the instance graph. -/
def IsFeasible (x : Instance) (s : Solution) : Prop :=
  ∃ I : Finset (Fin x.order), s = ⟨x.order, I⟩ ∧
    x.graph.IsIndepSet (I : Set (Fin x.order))

/-- Total weight, clipped at zero to meet the nonnegative-objective convention. -/
def objectiveValue (x : Instance) (s : Solution) : NNReal :=
  if h : s.1 = x.order then
    Real.toNNReal (weight x.weights (h ▸ s.2))
  else 0

end MaxWeightIndependentSet

/-- The mathematical optimization problem with its fixed canonical representations. -/
noncomputable def MaxWeightIndependentSet : Problem Instance Solution where
  direction := .maximize
  feasible := MaxWeightIndependentSet.IsFeasible
  value := MaxWeightIndependentSet.objectiveValue
  input := IndependentSetEncoding.input
  output := IndependentSetEncoding.output
  input_faithful := IndependentSetEncoding.input_faithful
  output_injective := IndependentSetEncoding.output_injective

end Lax633021
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph

open Lax633021 Lax633021.GraphClasses Lax633021.WeightedIndependentSet

open Lax228581.Treewidth Lax213208.OptimizationProblem CMSO

def Allowed (r : ℕ) (φ : Sentence) (x : Instance) (S : Finset (Fin x.order)) : Prop :=
  let H := x.graph.induce (S : Set (Fin x.order))
  HasTreewidthAtMost H r ∧ Models H φ

end Lax633021.InducedSubgraph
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

-- Lax633021.RoundedTargets
section
namespace Lax633021.RoundedTargets

open CMSO InducedSubgraph Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.WeightRounding Lax633021.RecursionDepth

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.RunningTime

def accuracy (k : ℕ) : ℚ := 1 / (k + 1 : ℚ)

def Certified (r : ℕ) (φ : Sentence) (x : Instance) (k : ℕ)
    (S : Finset (Fin x.order)) : Prop :=
  let ε := accuracy k
  let levels := max 1 (depth x.order)
  let δ := ε / (2 * levels)
  let w := copies x.weights ε
  ∃ u : ℕ, (∀ J, Allowed r φ x J → ∑ v ∈ J, w v ≤ u) ∧
    (1 - δ) ^ levels * (u : ℚ) ≤ ((∑ v ∈ S, w v : ℕ) : ℚ)

def Result (r : ℕ) (φ : Sentence) (x : Instance) (k : ℕ) : Option Solution → Prop
  | none => ¬ ∃ S, Allowed r φ x S
  | some s => ∃ S, s = ⟨x.order, S⟩ ∧ Allowed r φ x S ∧ Certified r φ x k S

end Lax633021.RoundedTargets
end

-- Lax633021.ChoiceReduction
section
namespace Lax633021.ChoiceReduction

open ComponentTable BoundaryLabels CMSO InducedSubgraph RoundedTargets ConflictClasses

open Lax633021 GraphClasses WeightedIndependentSet WeightRounding

open Lax213208.Approximation

open scoped Classical

variable {n m : ℕ}

structure Catalog (n m : ℕ) where
  source : Fin m → Fin n
  label : Fin m → Label n
  names : Fin m → SetOfVertices n

def Full (T : Catalog n m) (r h b : ℕ) :=
  (∀ i, (T.names i).card ≤ r) ∧
  ∀ v : Fin n, ∀ L : Label n, Small h b L → ∀ P : SetOfVertices n, P.card ≤ r →
    ∃ i, T.source i = v ∧ T.label i = L ∧ T.names i = P

def compatible (T : Catalog n m) (i j : Fin m) :=
  agree (T.label i) (T.label j) ∧ (T.source i ∈ T.names j ∨ T.source j ∈ T.names i)

def conflict (T : Catalog n m) (G : SimpleGraph (Fin n)) : SimpleGraph (Fin m) where
  Adj i j := i ≠ j ∧ (T.source i = T.source j ∨
    (G.Adj (T.source i) (T.source j) ∧ ¬ compatible T i j))
  symm := ⟨fun _ _ h => ⟨Ne.symm h.1,h.2.imp Eq.symm (fun a => ⟨a.1.symm,
    fun f => a.2 ⟨f.1.symm,f.2.symm⟩⟩)⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

def valid (T : Catalog n m) (G : SimpleGraph (Fin n)) (r : ℕ) (φ : Sentence) (i : Fin m) :=
  Valid r φ G (T.source i) ∅ [] (T.label i)

noncomputable def price (T : Catalog n m) (G : SimpleGraph (Fin n)) (r : ℕ) (φ : Sentence)
    (w : Fin n → ℕ) (i : Fin m) := if valid T G r φ i then w (T.source i) else 0

noncomputable def project (T : Catalog n m) (G : SimpleGraph (Fin n)) (r : ℕ) (φ : Sentence)
    (I : SetOfVertices m) := (I.filter (valid T G r φ)).image T.source

def precision (k : ℕ) := 8*(k+1)

def period (r k : ℕ) := r * precision k + 1

def height (r k : ℕ) := period r k ^ r

noncomputable def request (r : ℕ) (φ : Sentence) (x : Instance) (k : ℕ)
    (T : Catalog x.order m) : Instance :=
  ⟨m,conflict T x.graph,fun i => (price T x.graph r φ (copies x.weights (accuracy k)) i : ℚ)⟩

axiom reduce (r : ℕ) (φ : Sentence) (hφ : AdditiveHereditary φ) :
    ∃ c : ℕ, ∀ (C : GraphClass) (x : Instance) (k : ℕ),
      x.graph ∈ C x.order → Allowed r φ x ∅ →
      ∀ {m : ℕ} (T : Catalog x.order m),
        Full T r (height r k) (limit c (height r k) 0) →
        conflict T x.graph ∈ choices C r m ∧
        ∀ I : SetOfVertices m, IsApproximation MaxWeightIndependentSet
          (1+1/(precision k : ℝ)) (request r φ x k T) (⟨m,I⟩ : Solution) →
          Result r φ x k (some ⟨x.order,project T x.graph r φ I⟩)

end Lax633021.ChoiceReduction
end

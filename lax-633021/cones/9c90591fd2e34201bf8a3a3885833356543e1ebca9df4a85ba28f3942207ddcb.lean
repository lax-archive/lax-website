-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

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

def Call (r : ℕ) (φ : Sentence) (G : SimpleGraph (Fin n))
    (B U : SetOfVertices n) (J : Context B.card) (X : SetOfVertices n) : Prop :=
  X ⊆ U ∧ Replaces r φ (G.comap (port B)) (piece G B X) J

end Lax633021.GraphTables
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

end Lax633021.HeavyVertices
end

-- Lax633021.WeightedRelaxation
section
namespace Lax633021.WeightedRelaxation

open ComponentTable WeightedCuts HeavyVertices GraphTables BoundaryTables CMSO

open Lax633021.LinearRelaxation

variable {n l : ℕ}

noncomputable def pairs (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (w : Fin n → ℕ) (L A : SetOfVertices n) (y : MomentVector n l) :=
  ∑ v ∈ L, ∑ u ∈ L, if G.Adj u v then
    (w u : ℝ) * w v * value y (insert u (insert v A)) else 0

def Sparse (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (r : ℕ) (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l) :=
  ∀ A : SetOfVertices n, A ⊆ U → A.card ≤ l →
    (β : ℝ) * pairs G w L A y ≤ 2 * r * k * score w L A y

axiom valid (G : SimpleGraph (Fin n)) [DecidableRel G.Adj] (r : ℕ) (φ : Sentence)
    (hφ : AdditiveHereditary φ) (B U : SetOfVertices n) (J : Context B.card)
    (valid : Holds r φ (G.comap (port B)) J)
    (w : Fin n → ℕ) (k β : ℕ) (hk : 0 < k) (hb : 0 < β) (level : β ≤ l)
    (L : SetOfVertices n) (sub : L ⊆ U) (light : ∀ v ∈ U, v ∈ L ↔ β * w v ≤ k)
    (y : MomentVector n l) (hy : y ∈ hull w (Call r φ G B U J) k l) :
    Query w k β U L y ∧ Sparse G r w k β U L y ∧
      (∀ A : SetOfVertices n, A ⊆ U → A.card ≤ l + 2 → value y A ≤ 1) ∧
      (∀ A : SetOfVertices n, A ⊆ U → A.card ≤ l + 2 → ¬ Call r φ G B U J A → value y A = 0)

end Lax633021.WeightedRelaxation
end

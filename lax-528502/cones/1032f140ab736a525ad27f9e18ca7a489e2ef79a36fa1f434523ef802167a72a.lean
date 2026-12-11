-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.DeriveFintype

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth

/-- Two vertex sets are homogeneous in `G`: either every pair of vertices
across them is adjacent, or none is. -/
def Homogeneous {V : Type} (G : SimpleGraph V) (A B : Finset V) : Prop :=
  (∀ a ∈ A, ∀ b ∈ B, G.Adj a b) ∨ (∀ a ∈ A, ∀ b ∈ B, ¬ G.Adj a b)

/-- The red degree of a part `A` in a family of parts `P`: the number of
other parts of `P` that are not homogeneous with `A`. -/
noncomputable def redDegree {V : Type} (G : SimpleGraph V)
    (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ¬ Homogeneous G A B}.ncard

/-- The partition of a finite vertex type into singletons. -/
def singletonPartition (V : Type) [Fintype V] [DecidableEq V] :
    Finset (Finset V) :=
  Finset.univ.image fun v : V => ({v} : Finset V)

/-- A partition sequence of `G` in which every part has red degree at most
`d`: starting from the singleton partition, each step merges two parts into
one, until a single part remains. -/
structure PartitionSequence {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) where
  /-- The number of merge steps. -/
  stepCount : ℕ
  /-- The partition after each number of merge steps. -/
  partition : ℕ → Finset (Finset V)
  /-- The sequence starts at the singleton partition. -/
  starts : partition 0 = singletonPartition V
  /-- The sequence ends with a single part. -/
  ends : (partition stepCount).card ≤ 1
  /-- Each step merges two distinct parts into one and keeps all other
  parts. -/
  step_merges :
    ∀ i, i < stepCount → ∃ A ∈ partition i, ∃ B ∈ partition i, A ≠ B ∧
      partition (i + 1) = insert (A ∪ B) (((partition i).erase A).erase B)
  /-- Every part of every partition in the sequence has red degree at most
  `d`. -/
  redDegree_le :
    ∀ i, i ≤ stepCount → ∀ ⦃A⦄, A ∈ partition i →
      redDegree G (partition i) A ≤ d

/-- `G` has a partition sequence in which every part has red degree at most
`d`. -/
def HasTwinWidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) : Prop :=
  Nonempty (PartitionSequence G d)

end Lax228581.TwinWidth
end

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560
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

end Lax228581.Treewidth
end

-- Lax528502.TreeIndependence
section
namespace Lax528502.TreeIndependence

open Lax228581.Treewidth

variable {V : Type} [DecidableEq V]

/-- Exclusion of an induced complete bipartite graph with both sides of size t. -/
def InducedBicliqueFree (G : SimpleGraph V) (t : ℕ) : Prop :=
  ¬ ∃ A B : Finset V, A.card = t ∧ B.card = t ∧ Disjoint A B ∧
    G.IsIndepSet (A : Set V) ∧ G.IsIndepSet (B : Set V) ∧
    ∀ a ∈ A, ∀ b ∈ B, G.Adj a b

/-- The largest size of an independent set contained in a bag of the decomposition. -/
noncomputable def bagIndependenceNumber {G : SimpleGraph V} (D : TreeDecomposition G) : ℕ := by
  classical
  letI := D.nodeFintype
  exact (Finset.univ : Finset D.Node).sup fun i =>
    ((D.bag i).powerset.filter fun A : Finset V => G.IsIndepSet (A : Set V)).sup Finset.card

/-- The minimum bag independence number over the tree decompositions of G. -/
noncomputable def treeIndependenceNumber (G : SimpleGraph V) : ℕ :=
  sInf (Set.range fun D : TreeDecomposition G => bagIndependenceNumber D)

end Lax528502.TreeIndependence
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime
end Lax759944.RamPolytime
end

-- Lax528502.DecompositionAlgorithms
section
namespace Lax528502.DecompositionAlgorithms

open Lax183560 Lax228581.TwinWidth Lax228581.Treewidth

open Lax759944.RamPolytime Lax808846.Ram

/-- A finite graph, its vertex numbering, and a witnessing contraction sequence. -/
structure GraphWithTwoSequence where
  Vertex : Type
  [finiteVertices : Fintype Vertex]
  [decidableVertices : DecidableEq Vertex]
  n : ℕ
  order : Fin n ≃ Vertex
  graph : SimpleGraph Vertex
  sequence : PartitionSequence graph 2

attribute [instance] GraphWithTwoSequence.finiteVertices GraphWithTwoSequence.decidableVertices

end Lax528502.DecompositionAlgorithms
end

-- Lax528502.TreeIndependenceBound
section
namespace Lax528502.TreeIndependenceBound

open DecompositionAlgorithms Lax228581.TwinWidth Lax228581.Treewidth Lax808846.Ram TreeIndependence

variable {V : Type} [Fintype V] [DecidableEq V]

/-- For t ≥ 2, excluding an induced K_{t,t} bounds the tree-independence number. -/
axiom treeIndependence_le (G : SimpleGraph V) (t : ℕ) (ht : 2 ≤ t)
    (hfree : InducedBicliqueFree G t) (h : HasTwinWidthAtMost G 2) :
    treeIndependenceNumber G ≤ 84 * (t - 1)

end Lax528502.TreeIndependenceBound
end

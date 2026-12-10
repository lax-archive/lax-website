-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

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

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax528502.ContractionInput
section
namespace Lax528502
end Lax528502

namespace Lax528502.ContractionInput
end Lax528502.ContractionInput
end

-- Lax528502.TreeIndependence
section
namespace Lax528502.TreeIndependence

open Lax228581.Treewidth

variable {V : Type} [DecidableEq V]

/-- Every independent subset of a bag has at most k vertices. -/
def BagBound {G : SimpleGraph V} (D : TreeDecomposition G) (k : ℕ) : Prop :=
  ∀ i, ∀ A ⊆ D.bag i, G.IsIndepSet (A : Set V) → A.card ≤ k

/-- The largest size of an independent set contained in a bag of the decomposition. -/
noncomputable def bagIndependenceNumber {G : SimpleGraph V} (D : TreeDecomposition G) : ℕ := by
  classical
  letI := D.nodeFintype
  exact (Finset.univ : Finset D.Node).sup fun i =>
    ((D.bag i).powerset.filter fun A : Finset V => G.IsIndepSet (A : Set V)).sup Finset.card

/-- Bounding the maximum is equivalent to bounding every independent set in every bag. -/
theorem bagIndependenceNumber_le_iff {G : SimpleGraph V} (D : TreeDecomposition G) (k : ℕ) :
    bagIndependenceNumber D ≤ k ↔ BagBound D k := by
  classical
  simp [bagIndependenceNumber, BagBound, Finset.sup_le_iff]

end Lax528502.TreeIndependence
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560

namespace Lax183560.BranchDecompositions
end Lax183560.BranchDecompositions

namespace Lax183560.BranchDecompositions.BinaryTree
end Lax183560.BranchDecompositions.BinaryTree

namespace Lax183560.BranchDecompositions.BinaryTree.fork
end Lax183560.BranchDecompositions.BinaryTree.fork

namespace Lax183560.BranchDecompositions.BinaryTree.leaf
end Lax183560.BranchDecompositions.BinaryTree.leaf

namespace Lax183560.BranchDecompositions.BinaryTree.leaves
end Lax183560.BranchDecompositions.BinaryTree.leaves
end

-- Lax528502.MimWidth
section
namespace Lax528502.MimWidth.Decomposes
end Lax528502.MimWidth.Decomposes

namespace Lax528502.MimWidth.treeWord
end Lax528502.MimWidth.treeWord

namespace Lax528502.MimWidth

open Lax183560

variable {V : Type} [Fintype V] [DecidableEq V]

/-- Pairs are oriented from the cut side to its complement. Between the two
endpoint sets, the only edges are the matching pairs themselves. -/
structure InducedMatching (G : SimpleGraph V) (X : Finset V) (M : Finset (V × V)) : Prop where
  sides : ∀ e ∈ M, e.1 ∈ X ∧ e.2 ∉ X
  induced : ∀ e ∈ M, ∀ f ∈ M, G.Adj e.1 f.2 ↔ e = f

/-- The largest induced matching across a cut. -/
noncomputable def cutMim (G : SimpleGraph V) (X : Finset V) : ℕ := by
  classical
  exact (Finset.univ.filter (InducedMatching G X)).sup Finset.card

end Lax528502.MimWidth
end

-- Lax228581.Treewidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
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
end Lax528502.TreeIndependence
end

-- Lax528502.ChainCuts
section
namespace Lax528502.ChainCuts

variable {V : Type} [Fintype V] [DecidableEq V]

/-- For each chain and outside vertex, specify its neighbors on the inside. -/
structure Cover (G : SimpleGraph V) (X : Finset V) (r : ℕ) where
  neighbors : Fin r → V → Finset V
  sound : ∀ j v u, u ∈ neighbors j v → u ∈ X ∧ v ∉ X ∧ G.Adj u v
  nested : ∀ j v w, neighbors j v ⊆ neighbors j w ∨ neighbors j w ⊆ neighbors j v
  covers : ∀ u ∈ X, ∀ v ∉ X, G.Adj u v → ∃ j, u ∈ neighbors j v

/-- A cut covered by r chain graphs has induced matching number at most r. -/
axiom cutMim_le {G : SimpleGraph V} {X : Finset V} {r : ℕ}
    (C : Cover G X r) : MimWidth.cutMim G X ≤ r

end Lax528502.ChainCuts
end

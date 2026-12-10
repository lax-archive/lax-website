-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Powerset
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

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
namespace Lax183560.BranchDecompositions.BinaryTree.leaves
end Lax183560.BranchDecompositions.BinaryTree.leaves

namespace Lax183560.BranchDecompositions

inductive BinaryTree (α : Type) where
  | leaf : α → BinaryTree α
  | fork : BinaryTree α → BinaryTree α → BinaryTree α

end Lax183560.BranchDecompositions
end

-- Lax528502.MimWidth
section
namespace Lax528502.MimWidth.Decomposes
end Lax528502.MimWidth.Decomposes

namespace Lax528502.MimWidth.InducedMatching
end Lax528502.MimWidth.InducedMatching

namespace Lax528502.MimWidth

open Lax183560

variable {V : Type} [Fintype V] [DecidableEq V]

/-- Prefix notation for a branch tree. A fork is 0 and a leaf is its
vertex number plus 1. -/
def treeWord {n : ℕ} (order : Fin n ≃ V) : BranchDecompositions.BinaryTree V → List ℕ
  | .leaf v => [(order.symm v).val + 1]
  | .fork l r => 0 :: treeWord order l ++ treeWord order r

/-- The empty list represents the empty decomposition. -/
def encode {n : ℕ} (order : Fin n ≃ V) (T : Option (BranchDecompositions.BinaryTree V)) : List ℕ :=
  T.elim [] (treeWord order)

end Lax528502.MimWidth
end

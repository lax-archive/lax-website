-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax183560.BranchDecompositions
section
namespace Lax183560.BranchDecompositions
end Lax183560.BranchDecompositions
end

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
end Lax641446.GapReduction
end

-- Lax113256.Hierarchies
section
namespace Lax113256.Hierarchies

open Lax183560.BranchDecompositions Lax641446.GapReduction

variable {n : ℕ}

abbrev Side (n : ℕ) := Finset (Fin n)

abbrev Weight (n : ℕ) := Fin n → Fin n → ℕ

def between (w : Weight n) (A B : Side n) : ℕ := ∑ u ∈ A, ∑ v ∈ B, w u v

def boundary (w : Weight n) (S : Side n) : ℕ := between w S (Finset.univ \ S)

structure Multigraph where
  n : ℕ
  multiplicity : Weight n
  symmetric : ∀ i j, multiplicity i j = multiplicity j i
  loopless : ∀ i, multiplicity i i = 0

end Lax113256.Hierarchies
end

-- Lax641446.Clusters
section
namespace Lax641446.Clusters
end Lax641446.Clusters
end

-- Lax113256.CartesianPower
section
namespace Lax113256.CartesianPower

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters Lax113256.Hierarchies

def Expands (h : ℕ) (M : Multigraph) : Prop := ∀ S : Side M.n,
  h * S.card * (M.n - S.card) ≤ boundary M.multiplicity S

end Lax113256.CartesianPower
end

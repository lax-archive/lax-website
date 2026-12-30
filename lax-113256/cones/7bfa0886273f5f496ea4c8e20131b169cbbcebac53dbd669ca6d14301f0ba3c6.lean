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

/-- An undirected rational-capacity graph.  Zero capacities encode absent edges.
There are no input demand weights: all distinct pairs have demand one. -/
structure Graph where
  n : ℕ
  two_le : 2 ≤ n
  capacity : Fin n → Fin n → ℚ
  nonnegative : ∀ i j, 0 ≤ capacity i j
  symmetric : ∀ i j, capacity i j = capacity j i
  diagonal : ∀ i, capacity i i = 0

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

abbrev Weight (n : ℕ) := Fin n → Fin n → ℕ

structure Multigraph where
  n : ℕ
  multiplicity : Weight n
  symmetric : ∀ i j, multiplicity i j = multiplicity j i
  loopless : ∀ i, multiplicity i i = 0

/-- The sum of the multiplicities over unordered vertex pairs. -/
def Multigraph.edgeCount (M : Multigraph) : ℚ :=
  (∑ x, ∑ y, (M.multiplicity x y : ℚ)) / 2

end Lax113256.Hierarchies
end

-- Lax641446.Clusters
section
namespace Lax641446.Clusters

open Lax641446.FiniteCuts Lax641446.GapReduction

/-- Each unordered pair contributes one copy of its capacity. -/
def totalWeight (G : Graph) : ℚ := (∑ u, ∑ v, G.capacity u v) / 2

end Lax641446.Clusters
end

-- Lax113256.PowerCuts
section
namespace Lax113256.PowerCuts

open Lax641446.FiniteCuts

def Tuple (n : ℕ) : ℕ → Type
  | 0 => Unit
  | d+1 => Fin n × Tuple n d

instance instDecidableEqTuple (n : ℕ) : (d : ℕ) → DecidableEq (Tuple n d)
  | 0 => inferInstanceAs (DecidableEq Unit)
  | d+1 => letI := instDecidableEqTuple n d; inferInstanceAs (DecidableEq (Fin n × Tuple n d))

end Lax113256.PowerCuts
end

-- Lax113256.RoundedPower
section
namespace Lax113256.RoundedPower

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters Lax113256.Hierarchies Lax113256.PowerCuts

def rawEdge (J : Graph) : (d : ℕ) → Tuple J.n d → Tuple J.n d → ℚ
  | 0 => fun _ _ => 0
  | k+1 => fun (i,x) (j,y) =>
      (if x = y then J.capacity i j else 0) + (if i = j then rawEdge J k x y else 0)

def Numbered (J : Graph) (d : ℕ) (M : Multigraph) (e : Tuple J.n d ≃ Fin M.n) : Prop :=
  ∀ x y, M.multiplicity (e x) (e y) = ⌈(J.n : ℚ)^(d+1) * rawEdge J d x y⌉₊

axiom edge_count (J : Graph) (d : ℕ) (M : Multigraph) (e : Tuple J.n d ≃ Fin M.n)
    (edges : Numbered J d M e) :
    M.edgeCount ≤ (M.n : ℚ)^2 * (d * totalWeight J + 1)

end Lax113256.RoundedPower
end

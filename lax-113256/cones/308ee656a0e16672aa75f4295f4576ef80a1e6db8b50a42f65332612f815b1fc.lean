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
end Lax113256.Hierarchies
end

-- Lax641446.Clusters
section
namespace Lax641446.Clusters
end Lax641446.Clusters
end

-- Lax113256.PowerCuts
section
namespace Lax113256.PowerCuts
end Lax113256.PowerCuts
end

-- Lax113256.RoundedPower
section
namespace Lax113256.RoundedPower

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters Lax113256.Hierarchies Lax113256.PowerCuts

def q : ℚ := 39999 / 40000

axiom dimension (h : ℕ) (W : ℚ) :
  ∃ d : ℕ, 0 < d ∧ h ≤ 2^d ∧ (d:ℚ)*W*q^(d-1) ≤ 1

end Lax113256.RoundedPower
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax113256.PowerCuts
section
namespace Lax113256.PowerCuts

open Lax641446.FiniteCuts

def cross (a b : Bool) : ℚ := if a = true ∧ b = false then 1 else 0

def pairs {V : Type} [Fintype V] (f : V → Bool) : ℚ := ∑ u, ∑ v, cross (f u) (f v)

end Lax113256.PowerCuts
end

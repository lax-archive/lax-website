-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

structure Clause where
  first : Literal
  second : Literal
  third : Literal
  deriving DecidableEq

/-- Exactly three literals per clause; repetitions are permitted. -/
abbrev Formula := List Clause

end Lax641446.GapReduction
end

-- Lax641446.ClauseGates
section
namespace Lax641446.ClauseGates

open Lax641446.GapReduction

open scoped Classical

noncomputable section

def literals (c : Clause) : Fin 3 → Literal := ![c.first,c.second,c.third]

def positions {A : Type} (address : ℕ → A) (c : Clause) : Fin 3 → A := fun i => address ((literals c i).index)

def pattern (c : Clause) : Fin 3 → Bool := fun i => !(literals c i).positive

def publicValue {K A : Type} [Field K] (F : Formula) (address : ℕ → A) (s : Fin 3 → A) (a : Fin 3 → Bool) : K :=
  if ∃ c∈F, positions address c=s ∧ pattern c=a then 1 else 0

end

end Lax641446.ClauseGates
end

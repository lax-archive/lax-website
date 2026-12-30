-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

end Lax641446.FiniteWeights
end

-- Lax641446.SignedRectangles
section
namespace Lax641446.SignedRectangles

open Lax641446.FiniteWeights

open scoped BigOperators

noncomputable section

variable {b : ℕ}

def pair (f : Fin b → Fin b → ℝ) : ℝ := 𝔼 i, 𝔼 j, f i j

def classError (a : Fin b → Bool) (v : Fin b → Fin b → Bool) (s : Bool) : ℝ :=
  pair fun i j => if a i = s ∧ a j = s then disagree (v i j) s else 0

end

end Lax641446.SignedRectangles
end

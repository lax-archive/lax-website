-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic

-- Lax793645.FiniteProbability
section
namespace Lax793645.FiniteProbability

noncomputable section

open scoped BigOperators

abbrev Weight (A : Type*) := A → ℝ

def product {A B : Type*} (μ : Weight A) (ν : Weight B) : Weight (A × B) :=
  fun x => μ x.1 * ν x.2

end

end Lax793645.FiniteProbability
end

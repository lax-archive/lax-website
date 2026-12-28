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

def dominatedSupport {A : Type*} (x μ : Weight A) : Prop :=
  ∀ a, x a ≠ 0 → μ a ≠ 0

end

end Lax793645.FiniteProbability
end

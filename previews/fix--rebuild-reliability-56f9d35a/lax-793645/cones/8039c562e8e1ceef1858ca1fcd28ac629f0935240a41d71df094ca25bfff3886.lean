-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic

-- Lax793645.FiniteProbability
section
namespace Lax793645.FiniteProbability

noncomputable section

open scoped BigOperators

abbrev Weight (A : Type*) := A → ℝ

end

end Lax793645.FiniteProbability
end

-- Lax793645.MidpointEntropy
section
namespace Lax793645.MidpointEntropy

noncomputable section

open FiniteProbability

open scoped BigOperators

def potential {A : Type*} [Fintype A] (ρ : Weight A) : ℝ := ∑ x, ρ x * Real.log (ρ x)

end

end Lax793645.MidpointEntropy
end

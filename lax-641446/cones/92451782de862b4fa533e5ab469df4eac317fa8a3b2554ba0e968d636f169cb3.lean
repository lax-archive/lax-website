-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def disagree (b c : Bool) : ℝ := if b = c then 0 else 1

/-- The weight of a disagreement for two independent draws (not necessarily normalized). -/
def disagreement (w u : ι → ℝ) (h : ι → Bool) : ℝ :=
  ∑ i, w i * ∑ j, u j * disagree (h i) (h j)

end Lax641446.FiniteWeights
end

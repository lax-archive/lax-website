-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def total (w : ι → ℝ) : ℝ := ∑ i, w i

end Lax641446.FiniteWeights
end

-- Lax641446.WeightReplacement
section
namespace Lax641446.WeightReplacement

open Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

/-- The original law restricted to keys with zero retained demand. -/
noncomputable def auxiliaryWeights (w retained : ι → ℝ) : ι → ℝ := by
  classical
  exact fun i => if retained i = 0 then w i else 0

/-- The original law restricted to keys with nonzero retained demand. -/
noncomputable def supportedWeights (w retained : ι → ℝ) : ι → ℝ := by
  classical
  exact fun i => if retained i = 0 then 0 else w i

/-- Retain supported draws and replace all others by an independent retained-demand draw. -/
noncomputable def replacementWeights (w retained : ι → ℝ) : ι → ℝ :=
  fun i => supportedWeights w retained i + total (auxiliaryWeights w retained) * retained i

end Lax641446.WeightReplacement
end

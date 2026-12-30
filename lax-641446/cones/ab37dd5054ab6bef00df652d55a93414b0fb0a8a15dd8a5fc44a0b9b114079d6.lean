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

-- Lax641446.WeightNormalization
section
namespace Lax641446.WeightNormalization

open Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

noncomputable def normalized (l : ι → ℝ) : ι → ℝ := fun i => l i / total l

axiom normalized_le_twice {μ l : ι → ℝ} {ε : ℝ}
    (hμ : ∀ i, 0 ≤ μ i) (hle : ∀ i, l i ≤ μ i)
    (hε : ε ≤ 1 / 2) (hL : 1 - ε ≤ total l) :
    ∀ i, normalized l i ≤ 2 * μ i

end Lax641446.WeightNormalization
end

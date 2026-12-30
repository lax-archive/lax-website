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

end Lax641446.WeightReplacement
end

-- Lax641446.WeightReplication
section
namespace Lax641446.WeightReplication

open Lax641446.FiniteWeights

open Lax641446.WeightReplacement

variable {ι : Type*} [Fintype ι]

noncomputable def copies (K : ℕ) (p : ℝ) : ℕ := if 0 < p then ⌈(K : ℝ) * p⌉₊ else 1

noncomputable def population (K : ℕ) (p : ι → ℝ) : ℕ := ∑ i, copies K (p i)

noncomputable def countingWeights (K : ℕ) (p : ι → ℝ) : ι → ℝ :=
  fun i => (copies K (p i) : ℝ) / population K p

axiom auxiliary_counting_bound (K : ℕ) (hK : 0 < K) {p : ι → ℝ} {κ : ℝ}
    (hp : ∀ i, 0 ≤ p i) (hp₁ : total p = 1) (hκ : 0 < κ)
    (hKlarge : 4 * κ * Fintype.card ι ≤ K) :
    total (auxiliaryWeights (countingWeights K p) p) ≤ 1 / (4 * κ)

end Lax641446.WeightReplication
end

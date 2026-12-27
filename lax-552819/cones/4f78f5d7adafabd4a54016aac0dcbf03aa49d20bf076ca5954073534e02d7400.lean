-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Tactic

-- Lax552819.NoiseThresholds
section
namespace Lax552819.NoiseThresholds

structure Tuning (A b p : ℕ) where
  θ : ℕ → ℝ
  β : ℕ → ℝ
  u : ℕ → ℝ
  τ : ℝ
  ρ : ℝ
  initial : β 0 = 1/8
  noise : ∀ j, 0 < θ j ∧ θ j ≤ 1/8
  monotone : Antitone θ
  pattern : ∀ j, u j = θ j ^ p
  positive : ∀ j, 0 < β j
  mass : ∀ j, 0 < u j
  decreasing : ∀ j, β (j+1) ≤ β j
  scale : ∀ j, p * β (j+1) = u j * (β j / 2)
  precision : 0 < τ ∧ τ ≤ 1/128 ∧ ∀ j ≤ 2*b, 4*τ ≤ β j
  bias : 0 < ρ ∧ ρ ≤ 1/2 ∧ ∀ j ≤ 2*b, ρ ≤ u j
  budget : ∀ j ≤ 2*b, τ * Real.log 2 + 2*A*p * Real.binEntropy (2*θ j) ≤ β j / 2 * Real.log 2

axiom choose (A b p : ℕ) (hp : 0 < p) : Nonempty (Tuning A b p)

end Lax552819.NoiseThresholds
end

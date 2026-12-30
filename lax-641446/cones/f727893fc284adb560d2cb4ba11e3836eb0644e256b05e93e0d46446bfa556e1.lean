-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Probability.Moments.Variance
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

end Lax641446.FiniteWeights
end

-- Lax641446.ScoreMarking
section
namespace Lax641446.ScoreMarking

open MeasureTheory Lax641446.FiniteWeights Set

noncomputable section

def count {n : ℕ} {Ω : Fin n → Type} (hit : (i : Fin n) → Ω i → Bool) (x : (i : Fin n) → Ω i) : ℝ :=
  ∑ i, indicator (hit i (x i))

axiom tail {n : ℕ} {Ω : Fin n → Type} [∀ i, MeasurableSpace (Ω i)]
    (μ : (i : Fin n) → Measure (Ω i)) [∀ i, IsProbabilityMeasure (μ i)]
    (hit : (i : Fin n) → Ω i → Bool) (mh : ∀ i, Measurable (hit i))
    (hn : 0 < n) (b : ℝ) (pos : 0 < b) (means : ∀ i, (∫ x, indicator (hit i x) ∂μ i) ≤ b) :
    (Measure.pi μ).real {x | 2*n*b < count hit x} ≤ 1/(n*b)

end

end Lax641446.ScoreMarking
end

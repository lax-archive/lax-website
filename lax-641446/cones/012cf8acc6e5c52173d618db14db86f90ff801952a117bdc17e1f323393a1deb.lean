-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Probability.Moments.Variance
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights
end Lax641446.FiniteWeights
end

-- Lax641446.ScoreMarking
section
namespace Lax641446.ScoreMarking

open MeasureTheory Lax641446.FiniteWeights Set

noncomputable section

axiom marked {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (K m n : ℕ) (β p least : ℝ) (plain hits : Fin K → Set Ω) (shared : Set Ω)
    (hp : 0 < β) (hl : 0 < least) (l1 : least ≤ 1)
    (plain_bound : ∀ i, μ.real (plain i) ≤ 1/(m*β))
    (hit_bound : ∀ i, μ.real (hits i) ≤ 1/(m*β*least))
    (shared_bound : μ.real shared ≤ 2/(n*p)) :
    μ.real ((⋃ i, plain i) ∪ (⋃ i, hits i) ∪ shared) ≤ 2*K/(m*β*least)+2/(n*p)

end

end Lax641446.ScoreMarking
end

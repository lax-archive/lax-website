-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Convolution
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

-- Lax641446.ScoreSmoothing
section
namespace Lax641446.ScoreSmoothing

open MeasureTheory Set

noncomputable section

def density (ξ x : ℝ) := 15/(16*ξ)*(max (1-x^2/ξ^2) 0)^2

def densitySlope (ξ x : ℝ) := -(15/(4*ξ^3))*x*max (1-x^2/ξ^2) 0

axiom kernel (ξ : ℝ) (pos : 0<ξ) :
    ContDiff ℝ 1 (density ξ) ∧ HasCompactSupport (density ξ) ∧ (∀ x, HasDerivAt (density ξ) (densitySlope ξ x) x) ∧
    (∫ b, density ξ b)=1 ∧ (∫ b, |densitySlope ξ b|)=15/(8*ξ) ∧ (∫ b in 0..ξ, 2*b*(-densitySlope ξ b))=1

end

end Lax641446.ScoreSmoothing
end

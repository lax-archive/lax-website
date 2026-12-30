-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Convolution
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Pi

-- Lax641446.ScoreSmoothing
section
namespace Lax641446.ScoreSmoothing

open MeasureTheory Set

noncomputable section

def density (ξ x : ℝ) := 15/(16*ξ)*(max (1-x^2/ξ^2) 0)^2

def densitySlope (ξ x : ℝ) := -(15/(4*ξ^3))*x*max (1-x^2/ξ^2) 0

end

end Lax641446.ScoreSmoothing
end

-- Lax641446.VariationMeasure
section
namespace Lax641446.VariationMeasure

open MeasureTheory Set Lax641446.ScoreSmoothing

open scoped ENNReal

noncomputable section

def slopeLaw (lo hi ξ : ℝ) := (volume.restrict (Ioc lo hi)).withDensity (fun t => ENNReal.ofReal |densitySlope ξ t|)

def half (ξ : ℝ) := slopeLaw 0 ξ ξ

axiom half_law (ξ : ℝ) (h : 0<ξ) :
    IsFiniteMeasure (half ξ) ∧ (∀ᵐ t ∂half ξ, 0≤t ∧ t≤ξ) ∧
    (half ξ).real univ≤15/(8*ξ) ∧ (∫ t, 2*t ∂half ξ)=1

end

end Lax641446.VariationMeasure
end

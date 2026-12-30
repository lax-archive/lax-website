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

def smooth (ξ : ℝ) (h : ℝ → ℝ) (x : ℝ) := ∫ b, density ξ b*h (x+b)

def endpointCost (ξ : ℝ) (h : ℝ → ℝ) (x : ℝ) : ℝ :=
  ∫ b in 0..ξ, -densitySlope ξ b * |h (x+b)-h (x-b)|

axiom variation (ξ : ℝ) (pos : 0 < ξ) (h : ℝ → ℝ) (localInt : LocallyIntegrable h volume) (x : ℝ) :
    |deriv (smooth ξ h) x| ≤ endpointCost ξ h x

end

end Lax641446.ScoreSmoothing
end

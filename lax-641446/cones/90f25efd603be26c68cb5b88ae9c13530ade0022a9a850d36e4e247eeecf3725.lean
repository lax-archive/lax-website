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

end

end Lax641446.ScoreSmoothing
end

-- Lax641446.CellSmoothing
section
namespace Lax641446.CellSmoothing

open MeasureTheory Lax641446.ScoreSmoothing

noncomputable section

abbrev Vec (n : ℕ) := Fin n → ℝ

def kernel (n : ℕ) (ξ : ℝ) (v : Vec n) := ∏ i, density ξ (v i)

def axis (ξ : ℝ) : Measure ℝ := volume.withDensity (fun t => ENNReal.ofReal (density ξ t))

def law (n : ℕ) (ξ : ℝ) := Measure.pi (fun _ : Fin n => axis ξ)

axiom product (n : ℕ) (ξ : ℝ) (pos : 0 < ξ) : IsProbabilityMeasure (law n ξ) ∧
    law n ξ = volume.withDensity (fun v => ENNReal.ofReal (kernel n ξ v)) ∧
    ∀ᵐ v ∂law n ξ, ∀ i, |v i| ≤ ξ

end

end Lax641446.CellSmoothing
end

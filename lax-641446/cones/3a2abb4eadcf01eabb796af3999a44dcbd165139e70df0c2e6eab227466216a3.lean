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

-- Lax641446.CellSmoothing
section
namespace Lax641446.CellSmoothing

open MeasureTheory Lax641446.ScoreSmoothing

noncomputable section

abbrev Vec (n : ℕ) := Fin n → ℝ

def axis (ξ : ℝ) : Measure ℝ := volume.withDensity (fun t => ENNReal.ofReal (density ξ t))

def law (n : ℕ) (ξ : ℝ) := Measure.pi (fun _ : Fin n => axis ξ)

def raw {n : ℕ} (ξ : ℝ) (i : Fin (n+1)) (u : Vec (n+1)) (F : Vec (n+1) → ℝ) :=
  ∫ a in 0..ξ, -densitySlope ξ a * ∫ y : Vec n,
    |F (u+i.insertNth a y)-F (u+i.insertNth (-a) y)| ∂law n ξ

end

end Lax641446.CellSmoothing
end

-- Lax641446.VariationMeasure
section
namespace Lax641446.VariationMeasure

open MeasureTheory Set Lax641446.ScoreSmoothing

open scoped ENNReal

noncomputable section

def slopeLaw (lo hi ξ : ℝ) := (volume.restrict (Ioc lo hi)).withDensity (fun t => ENNReal.ofReal |densitySlope ξ t|)

def half (ξ : ℝ) := slopeLaw 0 ξ ξ

axiom slice {n : ℕ} (ξ : ℝ) (h : 0<ξ) (i : Fin (n+1)) (F : Lax641446.CellSmoothing.Vec (n+1) → ℝ)
    (mf : Measurable F) (C : ℝ) (bound : ∀ v, |F v|≤C) :
    Lax641446.CellSmoothing.raw ξ i 0 F =
    ∫ z : ℝ × Lax641446.CellSmoothing.Vec n, |F (i.insertNth z.1 z.2)-F (i.insertNth (-z.1) z.2)|
      ∂(half ξ).prod (Lax641446.CellSmoothing.law n ξ)

end

end Lax641446.VariationMeasure
end

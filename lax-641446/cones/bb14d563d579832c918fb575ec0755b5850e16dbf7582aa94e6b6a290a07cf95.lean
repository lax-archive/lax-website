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

def smoothed {n : ℕ} (ξ : ℝ) (F : Vec n → ℝ) (u : Vec n) := ∫ v, F (u+v) ∂law n ξ

def gradient {n : ℕ} (ξ : ℝ) (F : Vec n → ℝ) (u : Vec n) (i : Fin n) :=
  fderiv ℝ (smoothed ξ F) u (Pi.single i 1)

def slice {n : ℕ} (ξ : ℝ) (i : Fin (n+1)) (u : Vec (n+1)) (F : Vec (n+1) → ℝ) (a : ℝ) :=
  ∫ y : Vec n, F (u+i.insertNth a y) ∂law n ξ

def raw {n : ℕ} (ξ : ℝ) (i : Fin (n+1)) (u : Vec (n+1)) (F : Vec (n+1) → ℝ) :=
  ∫ a in 0..ξ, -densitySlope ξ a * ∫ y : Vec n,
    |F (u+i.insertNth a y)-F (u+i.insertNth (-a) y)| ∂law n ξ

axiom coordinate {n : ℕ} (ξ : ℝ) (pos : 0 < ξ) (F : Vec (n+1) → ℝ) (mf : Measurable F)
    (C : ℝ) (cap : ∀ v, |F v| ≤ C) (u : Vec (n+1)) (i : Fin (n+1)) :
    gradient ξ F u i = (∫ a in 0..ξ, -densitySlope ξ a * (slice ξ i u F a - slice ξ i u F (-a))) ∧
    |gradient ξ F u i| ≤ raw ξ i u F

end

end Lax641446.CellSmoothing
end

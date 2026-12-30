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

end

end Lax641446.CellSmoothing
end

-- Lax641446.ProjectedGradients
section
namespace Lax641446.ProjectedGradients

open MeasureTheory Lax641446.CellSmoothing Lax641446.ScoreSmoothing

noncomputable section

variable {n m : ℕ}

def liftCells (π : Fin m → Fin n) (u : Vec n) : Vec m := fun j => u (π j)

def earlier (π : Fin m → Fin n) (η : ℝ) (F : Vec m → ℝ) (v : Vec m) :=
  ∫ r, F (v+liftCells π r) ∂law n η

variable {Ω : Type} [MeasurableSpace Ω]

def averaged (μ : Measure Ω) (F : Vec n → Ω → ℝ) (v : Vec n) := ∫ ω, F v ω ∂μ

def cost (μ : Measure Ω) (η : ℝ) (F G : Vec (n+1) → Ω → ℝ) (u : Vec (n+1)) (i : Fin (n+1)) :=
  ∫ b in (-η)..η, |densitySlope η b| * ∫ y : Vec n,
    ∫ ω, |F (u+i.insertNth b y) ω-G (u+i.insertNth b y) ω| ∂μ ∂law n η

def withFine (π : Fin m → Fin n) (F : Vec m → Ω → ℝ) (r : Vec n) (z : Vec m × Ω) :=
  F (liftCells π r+z.1) z.2

def withoutFine (m : ℕ) (G : Vec n → Ω → ℝ) (r : Vec n) (z : Vec m × Ω) := G r z.2

def projectedCost (π : Fin m → Fin (n+1)) (μ : Measure Ω) (η ξ : ℝ)
    (F : Vec m → Ω → ℝ) (G : Vec (n+1) → Ω → ℝ) (u : Vec (n+1)) :=
  ∑ i, cost ((law m ξ).prod μ) η (withFine π F) (withoutFine m G) u i

axiom funded (π : Fin m → Fin (n+1)) (μ : Measure Ω) [IsProbabilityMeasure μ] (η ξ : ℝ)
    (hη : 0 < η) (hξ : 0 < ξ) (F : Vec m → Ω → ℝ) (G : Vec (n+1) → Ω → ℝ)
    (mf : Measurable (Function.uncurry F)) (mg : Measurable (Function.uncurry G)) (C : ℝ)
    (cf : ∀ v ω, |F v ω| ≤ C) (cg : ∀ v ω, |G v ω| ≤ C) (u : Vec (n+1)) :
    (∑ i, |(∑ j, if π j = i then gradient ξ (earlier π η (averaged μ F)) (liftCells π u) j else 0)
       - gradient η (averaged μ G) u i|) ≤ projectedCost π μ η ξ F G u

end

end Lax641446.ProjectedGradients
end

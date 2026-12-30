-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.Calculus.ContDiff.Convolution
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.ScorePathSlope
section
namespace Lax641446.ScorePathSlope

open MeasureTheory Set

open scoped Interval BigOperators

noncomputable section

variable {I : Type} [Fintype I]

def derivative (σ w : I → ℝ) (K : ℝ → I → ℝ) (u : ℝ) := ∑ z, w z*(σ z*K u z)

def defect (σ : I → ℝ) (K : ℝ → I → ℝ) (u : ℝ) := ∑ z, (|K u z|-σ z*K u z)

axiom expected {Z : Type} [MeasurableSpace Z] (P : Measure Z)
    (a b : Z → ℝ) (f : Z → ℝ → ℝ) (σ w : Z → I → ℝ) (K : Z → ℝ → I → ℝ) (Δ ν : ℝ)
    (sign : ∀ x z, |σ x z|≤1) (speed : ∀ x z, 0≤w x z ∧ w x z≤2)
    (path : ∀ x u, u∈Icc (0:ℝ) 1 → HasDerivAt (f x) (derivative (σ x) (w x) (K x) u) u)
    (di : ∀ x, IntervalIntegrable (derivative (σ x) (w x) (K x)) volume 0 1)
    (ld : ∀ x, IntervalIntegrable (defect (σ x) (K x)) volume 0 1)
    (ab : Integrable (fun x => max (a x-b x) 0) P)
    (li : Integrable (fun x => |a x-f x 0|) P) (ri : Integrable (fun x => |b x-f x 1|) P)
    (cost : Integrable (fun x => ∫ u in (0:ℝ)..1, defect (σ x) (K x) u) P)
    (left : (∫ x, |a x-f x 0| ∂P)≤Δ*ν) (right : (∫ x, |b x-f x 1| ∂P)≤Δ*ν)
    (fine : (∫ x, (∫ u in (0:ℝ)..1, defect (σ x) (K x) u) ∂P)≤4*Δ*ν) :
    (∫ x, max (a x-b x) 0 ∂P)≤10*Δ*ν

end

end Lax641446.ScorePathSlope
end

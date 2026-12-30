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

axiom decrease (f : ℝ → ℝ) (a b : ℝ) (σ w : I → ℝ) (K : ℝ → I → ℝ)
    (sign : ∀ z, |σ z|≤1) (speed : ∀ z, 0≤w z ∧ w z≤2)
    (path : ∀ u∈Icc (0:ℝ) 1, HasDerivAt f (derivative σ w K u) u)
    (di : IntervalIntegrable (derivative σ w K) volume 0 1) (ld : IntervalIntegrable (defect σ K) volume 0 1) :
    max (a-b) 0 ≤ |a-f 0|+|b-f 1|+2*(∫ u in (0:ℝ)..1, defect σ K u)

end

end Lax641446.ScorePathSlope
end

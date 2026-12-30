-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Expect
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.ScorePathEndpoints
section
namespace Lax641446.ScorePathEndpoints

open MeasureTheory

noncomputable section

variable {Z A : Type} [MeasurableSpace Z] [MeasurableSpace A]

def width (P : Measure Z) (lo hi : Z → ℝ) := ∫ z, hi z-lo z ∂P

def loss (P : Measure Z) (x y : Z → ℝ) := ∫ z, max (x z-y z) 0 ∂P

axiom ordered (P : Measure Z) (l h l' h' : Z → ℝ)
    (il : Integrable l P) (ih : Integrable h P) (il' : Integrable l' P) (ih' : Integrable h' P) :
    max (width P l h-width P l' h') 0≤loss P h h'+loss P l' l

end

end Lax641446.ScorePathEndpoints
end

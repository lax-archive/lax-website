-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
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
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights

variable {ι : Type*} [Fintype ι]

def indicator (b : Bool) : ℝ := if b then 1 else 0

end Lax641446.FiniteWeights
end

-- Lax641446.ExteriorSelection
section
namespace Lax641446.ExteriorSelection
end Lax641446.ExteriorSelection
end

-- Lax641446.EntropyRounding
section
namespace Lax641446.EntropyRounding

open Lax641446.ExteriorSelection Lax641446.FiniteWeights

noncomputable section

def boolean (A x : ℝ) := decide (A/2 < x)

def defect (A y : ℝ) := y*Real.log (A/y)

axiom threshold_error {A x y : ℝ} (hA : 0 < A) (hy : 0 ≤ y) (hxy : y ≤ x) (hyA : y ≤ A) :
    |x-A*indicator (boolean A x)| ≤ x-y+2*defect A y

end

end Lax641446.EntropyRounding
end

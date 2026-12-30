-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.ExteriorSelection
section
namespace Lax641446.ExteriorSelection
end Lax641446.ExteriorSelection
end

-- Lax641446.EntropyRounding
section
namespace Lax641446.EntropyRounding
end Lax641446.EntropyRounding
end

-- Lax641446.PrefixLaws
section
namespace Lax641446.PrefixLaws
end Lax641446.PrefixLaws
end

-- Lax641446.ScoreMarginals
section
namespace Lax641446.ScoreMarginals
end Lax641446.ScoreMarginals
end

-- Lax641446.ScoreNoiseSpectrum
section
namespace Lax641446.ScoreNoiseSpectrum

open MeasureTheory Lax641446.ScoreMarginals Lax641446.ExteriorSelection Lax641446.PrefixLaws Lax641446.EntropyRounding

noncomputable section

variable {ι : Type} [Fintype ι] [DecidableEq ι] {X : ι → Type} [∀ i, MeasurableSpace (X i)]

variable (μ : (i : ι) → Measure (X i)) {n : ℕ}

def retained (slot : ι → Fin n) (m : Fin n → Bool) : Finset ι := Finset.univ.filter (fun i => m (slot i))

end

end Lax641446.ScoreNoiseSpectrum
end

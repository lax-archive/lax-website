-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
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

-- Lax641446.ScorePathForcing
section
namespace Lax641446.ScorePathForcing

open Lax641446.ExteriorSelection Lax641446.EntropyRounding Lax641446.PrefixLaws

open scoped BigOperators Classical

noncomputable section

axiom defect {I : Type} [Fintype I] (marked : Finset I) (K σ : I → ℝ)
    (sign : ∀ z, |σ z|≤1) (β freq : ℝ) (positive : 0<β) (nonnegative : 0≤freq) (unit : freq≤1)
    (good : ∀ z, z∉marked → freq≤2*β) :
    (∑ z, (|K z|-σ z*K z))*(freq/β) ≤
      2*(∑ z, (|K z|-σ z*K z))+(2/β)*∑ z∈marked, |K z|

end

end Lax641446.ScorePathForcing
end

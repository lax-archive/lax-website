-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction
end Lax641446.GapReduction
end

-- Lax641446.MatrixEncoding
section
namespace Lax641446.MatrixEncoding
end Lax641446.MatrixEncoding
end

-- Lax641446.ScoreKeys
section
namespace Lax641446.ScoreKeys
end Lax641446.ScoreKeys
end

-- Lax641446.KeyWriters
section
namespace Lax641446.KeyWriters

open Lax641446.ScoreKeys Lax641446.MatrixEncoding Lax641446.GapReduction

noncomputable section

open scoped Classical

def name {b : ℕ} (x : Option (Fin b)) := ((finSuccEquiv b).symm x).val

end

end Lax641446.KeyWriters
end

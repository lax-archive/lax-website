-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.Separable
import Mathlib.RingTheory.PowerSeries.Expand

-- Lax641446.TowerSeries
section
namespace Lax641446.TowerSeries

open scoped Classical BigOperators

noncomputable section

variable {K : Type} [Field K]

axiom solution [CharP K 2] (s : ℕ) (positive : 0<s) (b : PowerSeries K) (β : K) (constant : β^(2^s)+β=b.coeff 0) :
    ∃! y : PowerSeries K, y.coeff 0=β ∧ y^(2^s)+y=b

end

end Lax641446.TowerSeries
end

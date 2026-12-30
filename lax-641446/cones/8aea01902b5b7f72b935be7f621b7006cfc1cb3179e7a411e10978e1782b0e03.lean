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

axiom split [CharP K 2] [IsAlgClosed K] (s : ℕ) (positive : 0<s) (b : PowerSeries K) :
    ∃ y : Fin (2^s) ↪ PowerSeries K, ∀ z : PowerSeries K, z^(2^s)+z=b ↔ z∈Set.range y

end

end Lax641446.TowerSeries
end

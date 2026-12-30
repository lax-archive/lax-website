-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.Separable
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.PowerSeries.Expand
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral
end Lax641446.TowerIntegral
end

-- Lax641446.TowerSplit
section
namespace Lax641446.TowerSplit

open scoped Classical BigOperators

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

axiom product (R : Type) [CommRing R] (n : ℕ) (h : Fin n → R) :
    Algebra.norm R h = ∏ i, h i

end

end Lax641446.TowerSplit
end

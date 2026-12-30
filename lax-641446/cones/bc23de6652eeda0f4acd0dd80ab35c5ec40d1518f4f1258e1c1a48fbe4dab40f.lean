-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

end

end Lax641446.TowerIntegral
end

-- Lax641446.TowerPole
section
namespace Lax641446.TowerPole
end Lax641446.TowerPole
end

-- Lax641446.TowerExtension
section
namespace Lax641446.TowerExtension

open Polynomial Lax641446.TowerPole Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

axiom inverse_at_pole (b : LaurentSeries K) (pole : b.order = -1) :
    ∃ a : PowerSeries K, a.order=1 ∧ incl K a = b⁻¹

end

end Lax641446.TowerExtension
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Transitivity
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

-- Lax641446.TowerNorm
section
namespace Lax641446.TowerNorm

open Lax641446.TowerPole Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

axiom regular (a : PowerSeries K) (d : ℕ) (order : a.order=d) :
    (incl K a).order=(d:ℤ)

end

end Lax641446.TowerNorm
end

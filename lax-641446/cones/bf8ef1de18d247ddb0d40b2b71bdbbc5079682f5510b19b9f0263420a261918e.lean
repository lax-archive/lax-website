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
end Lax641446.TowerIntegral
end

-- Lax641446.TowerInfinity
section
namespace Lax641446.TowerInfinity

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K F : Type} [Field K] [Field F]

def rhs (r : ℕ) (x : F) := ((x⁻¹)^r + x⁻¹)⁻¹

end

end Lax641446.TowerInfinity
end

-- Lax641446.TowerOrderGrowth
section
namespace Lax641446.TowerOrderGrowth

open Lax641446.TowerInfinity

variable {K : Type} [Field K]

axiom step (r : ℕ) (large : 1<r) (x : LaurentSeries K) :
    |x.order| ≤ |(x^r+x).order| ∧ |(rhs r x).order| ≤ r*|(x^r+x).order|

end Lax641446.TowerOrderGrowth
end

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

axiom shifted [CharP K 2] (s : ℕ) (positive : 0<s) (n e : ℕ) (y : Fin (n+1) → LaurentSeries K)
    (steps : ∀ i : Fin n, (y i.castSucc)^(2^s)+y i.castSucc=rhs (2^s) (y i.succ))
    (initial : |(rhs (2^s) (y (Fin.last n))).order|≤((2^s:ℕ):ℤ)*e)
    (c : LaurentSeries K) (fixed : c^(2^s)=c) (i : Fin n) :
    |(y i.castSucc-c).order|≤((2^s:ℕ):ℤ)^n*e

end Lax641446.TowerOrderGrowth
end

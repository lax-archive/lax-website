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

-- Lax641446.TowerInfinity
section
namespace Lax641446.TowerInfinity

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K F : Type} [Field K] [Field F]

def rhs (r : ℕ) (x : F) := ((x⁻¹)^r + x⁻¹)⁻¹

def nextPolynomial (r : ℕ) (x : F) : Polynomial F := X^r + X - C (rhs r x)

axiom step (r : ℕ) (large : 1<r) (x : F) (v : F →+* LaurentSeries K)
    (pole : v x=(incl K PowerSeries.X)⁻¹) :
    let p := nextPolynomial r x
    Irreducible p ∧ p.natDegree=r ∧ ∃ next : AdjoinRoot p →+* LaurentSeries K,
      next (AdjoinRoot.root p) = (incl K PowerSeries.X)⁻¹

end

end Lax641446.TowerInfinity
end

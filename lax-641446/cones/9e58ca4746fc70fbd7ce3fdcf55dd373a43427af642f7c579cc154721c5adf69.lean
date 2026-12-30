-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerPole
section
namespace Lax641446.TowerPole

open Polynomial

noncomputable section

variable {K : Type} [Field K]

def reciprocal (a : PowerSeries K) (r : ℕ) : Polynomial (PowerSeries K) :=
  X^r - (C a * X^(r-1) + C a)

def localPolynomial (a : PowerSeries K) (r : ℕ) : Polynomial (LaurentSeries K) :=
  (reciprocal a r).map (algebraMap (PowerSeries K) (LaurentSeries K))

end

end Lax641446.TowerPole
end

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

end

end Lax641446.TowerIntegral
end

-- Lax641446.TowerRamification
section
namespace Lax641446.TowerRamification

open Polynomial Lax641446.TowerIntegral Lax641446.TowerPole

noncomputable section

variable {K : Type} [Field K]

def equation (r : ℕ) (b : LaurentSeries K) : Polynomial (LaurentSeries K) := X^r+X-C b

axiom reciprocal_equiv (a : PowerSeries K) (ord : a.order=1) (r : ℕ) (large : 1<r) :
    let p := equation r (incl K a)⁻¹
    let q := localPolynomial a r
    ∃ e : AdjoinRoot p ≃ₐ[LaurentSeries K] AdjoinRoot q,
      e (AdjoinRoot.root p)*AdjoinRoot.root q=1

end

end Lax641446.TowerRamification
end

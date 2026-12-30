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
end Lax641446.TowerPole
end

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

def parameterMap (z : PowerSeries K) (hz : z.constantCoeff=0) : PowerSeries K →+* PowerSeries K :=
  (PowerSeries.substAlgHom (R:=K) (PowerSeries.HasSubst.of_constantCoeff_zero hz)).toRingHom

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

axiom step [CharP K 2] (b : LaurentSeries K) (ord : b.order= -1) (r : ℕ) (large : 1<r) :
    let p := equation r b
    ∃ (z : PowerSeries K) (hz : z.constantCoeff=0) (ι : LaurentSeries K →+* LaurentSeries K)
        (e : AdjoinRoot p ≃+* LaurentSeries K),
      z.order=r ∧ (∀ h : PowerSeries K, ι (incl K h)=incl K (parameterMap z hz h)) ∧
      (∀ c : LaurentSeries K, e (AdjoinRoot.of p c)=ι c) ∧
      e (AdjoinRoot.root p)=(incl K PowerSeries.X)⁻¹ ∧
      ∀ y : LaurentSeries K, y≠0 → (Algebra.norm (LaurentSeries K) (e.symm y)).order=y.order

end

end Lax641446.TowerRamification
end

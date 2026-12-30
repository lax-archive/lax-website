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

-- Lax641446.TowerNorm
section
namespace Lax641446.TowerNorm

open Lax641446.TowerPole Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

axiom ramified [CharP K 2] (a : PowerSeries K) (order : a.order=1) (r : ℕ) (large : 1<r) :
    ∃ e : AdjoinRoot (localPolynomial a r) ≃+* LaurentSeries K,
      e (AdjoinRoot.root (localPolynomial a r))=incl K PowerSeries.X ∧
      ∀ y : LaurentSeries K, y≠0 → (Algebra.norm (LaurentSeries K) (e.symm y)).order=y.order

end

end Lax641446.TowerNorm
end

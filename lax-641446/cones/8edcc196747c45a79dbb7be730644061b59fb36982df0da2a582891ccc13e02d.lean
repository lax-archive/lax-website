-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.Determinant
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.FreeModule.Finite.Quotient
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral
end Lax641446.TowerIntegral
end

-- Lax641446.TowerCodimension
section
namespace Lax641446.TowerCodimension

open Lax641446.TowerIntegral Matrix

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

axiom determinant {S : Type} [CommRing S] [Algebra (LaurentSeries K) S]
    (N B : ℕ) (b : Fin N → S) (M : Matrix (Fin N) (Fin N) (LaurentSeries K))
    (power : Algebra.discr (LaurentSeries K) b=1)
    (localOrder : (Algebra.discr (LaurentSeries K) (b ᵥ* M.map (algebraMap (LaurentSeries K) S))).order+2*B=2*N) :
    M.det.order=(N:ℤ)-B

end

end Lax641446.TowerCodimension
end

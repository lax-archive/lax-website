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

axiom count (r : ℕ) (n B d R : ℕ → ℕ) (n0 : n 0=1) (B0 : B 0=1) (d0 : d 0=0)
    (degree : ∀ j, n (j+1)=r*n j)
    (branches : ∀ j, B (j+1)+(r-1)*R j=r*B j)
    (discr : ∀ j, d (j+1)=r*d j+2*(r-1)*R j) :
    ∀ j, d j+2*B j=2*n j

end

end Lax641446.TowerCodimension
end

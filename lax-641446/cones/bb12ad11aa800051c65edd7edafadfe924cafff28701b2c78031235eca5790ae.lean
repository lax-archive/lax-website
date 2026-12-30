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

abbrev LatticeMap (K : Type) [Field K] (N : ℕ) := Module.End (PowerSeries K) (Fin N → PowerSeries K)

def permitted {V : Type} [AddCommGroup V] [Module K V] {N r : ℕ}
    (f : Fin (r+1) → LatticeMap K N) (jets : Fin (r+1) → V →ₗ[K] (Fin N → PowerSeries K)) :
    Submodule K V := ⨅ i, ((LinearMap.range (f i)).restrictScalars K).comap (jets i)

axiom dimension {V : Type} [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    (N r H : ℕ) (room : r+1≤H) (ambient : Module.finrank K V=N*(1+(r+1)*H))
    (f : Fin (r+1) → LatticeMap K N) (inj : ∀ i, Function.Injective (f i))
    (jets : Fin (r+1) → V →ₗ[K] (Fin N → PowerSeries K))
    (δ : Fin (r+1) → ℕ) (bound : ∀ i, δ i≤N)
    (indices : ∀ i, (f i).det.order.toNat=N*(if i=Fin.last r then H-(r+1) else H)+δ i) :
    N≤Module.finrank K (permitted f jets)

end

end Lax641446.TowerCodimension
end

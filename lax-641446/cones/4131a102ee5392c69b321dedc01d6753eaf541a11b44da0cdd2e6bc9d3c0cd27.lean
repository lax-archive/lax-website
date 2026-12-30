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

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

end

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

axiom scaled (N h δ : ℕ) (M : Matrix (Fin N) (Fin N) (LaurentSeries K)) (nz : M.det≠0) (ord : M.det.order=δ)
    (f : LatticeMap K N)
    (changed : (LinearMap.toMatrix (Pi.basisFun (PowerSeries K) (Fin N)) (Pi.basisFun (PowerSeries K) (Fin N)) f).map (incl K)
      =(incl K PowerSeries.X)^h • M) : f.det.order.toNat=N*h+δ

end

end Lax641446.TowerCodimension
end

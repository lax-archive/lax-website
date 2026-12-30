-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Data.List.OfFn
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.FieldTheory.Separable
import Mathlib.GroupTheory.Index
import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.AlgebraTower
import Mathlib.RingTheory.Algebraic.Basic
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Basic
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Expand
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.RingTheory.TensorProduct.Basic
import Mathlib.Tactic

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

end

end Lax641446.TowerInfinity
end

-- Lax641446.TowerField
section
namespace Lax641446.TowerField

open Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

structure Level (K : Type) [Field K] (r n : ℕ) where
  F : Type
  [field : Field F]
  [base : Algebra (RatFunc K) F]
  x : Fin (n+1) → F
  initial : x (Fin.last n) = algebraMap (RatFunc K) F RatFunc.X⁻¹
  equations : ∀ i : Fin n, (x i.castSucc)^r + x i.castSucc = rhs r (x i.succ)
  basis : Module.Basis (Fin n → Fin r) (RatFunc K) F
  monomials : ∀ u, basis u = ∏ i : Fin n, (x i.castSucc)^(u i:ℕ)
  trace_one : ∀ [CharP K 2] (s : ℕ), 0<s → r=2^s → Algebra.discr (RatFunc K) basis=1
  embed : F →+* LaurentSeries K
  pole : embed (x 0) = (incl K PowerSeries.X)⁻¹

attribute [instance] Level.field Level.base

end

end Lax641446.TowerField
end

-- Lax641446.TowerGoodFiber
section
namespace Lax641446.TowerGoodFiber
end Lax641446.TowerGoodFiber
end

-- Lax641446.TowerNormPolynomial
section
namespace Lax641446.TowerNormPolynomial
end Lax641446.TowerNormPolynomial
end

-- Lax641446.TowerParameter
section
namespace Lax641446.TowerParameter
end Lax641446.TowerParameter
end

-- Lax641446.TowerPoints
section
namespace Lax641446.TowerPoints

open scoped Classical BigOperators

noncomputable section

variable (K : Type) [Field K] [Fintype K] [CharP K 2]

def trace (s : ℕ) : K →+ K := (iterateFrobenius K 2 s).toAddMonoidHom + AddMonoidHom.id K

def good (s : ℕ) := Finset.univ.filter (fun x : K => trace K s x ≠ 0)

end

end Lax641446.TowerPoints
end

-- Lax641446.TowerRationalFiber
section
namespace Lax641446.TowerRationalFiber

open Lax641446.TowerField Lax641446.TowerParameter Lax641446.TowerIntegral

open Lax641446.TowerNormPolynomial Lax641446.TowerGoodFiber

open scoped Classical BigOperators

noncomputable section

variable {F k : Type} [Field F] [Fintype F] [CharP F 2] [Field k] [Algebra F k]

abbrev Bases (F : Type) [Field F] [Fintype F] [CharP F 2] (s : ℕ) := ↥(Lax641446.TowerPoints.good F s)

end

end Lax641446.TowerRationalFiber
end

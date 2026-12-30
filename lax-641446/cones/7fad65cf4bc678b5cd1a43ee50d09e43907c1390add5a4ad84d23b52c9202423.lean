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

/-- Solutions in a field over the rational base evaluate all global functions. -/
def AllowsEvaluation {K : Type} [Field K] {r n : ℕ} (L : Level K r n) : Prop :=
  ∀ (T : Type) [Field T] (base : RatFunc K →+* T) (y : Fin (n+1) → T),
    y (Fin.last n)=base RatFunc.X⁻¹ →
    (∀ i : Fin n, (y i.castSucc)^r+y i.castSucc=rhs r (y i.succ)) →
    ∃ φ : L.F →+* T, (∀ c, φ (algebraMap (RatFunc K) L.F c)=base c) ∧
      ∀ i, φ (L.x i)=y i

end

end Lax641446.TowerField
end

-- Lax641446.TowerGoodFiber
section
namespace Lax641446.TowerGoodFiber

open Lax641446.TowerField Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped TensorProduct

noncomputable section

variable {K : Type} [Field K]

abbrev Points (r n : ℕ) := Fin n → Fin r

end

end Lax641446.TowerGoodFiber
end

-- Lax641446.TowerNormPolynomial
section
namespace Lax641446.TowerNormPolynomial

open Polynomial Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

def translate (a : K) : Polynomial K →+* PowerSeries K := coeToPowerSeries.ringHom.comp (taylorEquiv a).toRingHom

def finitePoint (a : K) : RatFunc K →+* LaurentSeries K :=
  IsFractionRing.lift (g:=(incl K).comp (translate a))
    ((IsFractionRing.injective (PowerSeries K) (LaurentSeries K)).comp ((coe_injective K).comp (taylor_injective a)))

end

end Lax641446.TowerNormPolynomial
end

-- Lax641446.TowerParameter
section
namespace Lax641446.TowerParameter

open Lax641446.TowerIntegral Lax641446.TowerNormPolynomial Polynomial

noncomputable section

variable (K : Type) [Field K]

def reciprocal : RatFunc K →+* RatFunc K :=
  IsFractionRing.lift (A:=Polynomial K) (K:=RatFunc K) (L:=RatFunc K) (g:=(aeval ((RatFunc.X : RatFunc K)⁻¹)).toRingHom)
    (by change Function.Injective (aeval ((RatFunc.X : RatFunc K)⁻¹))
        exact transcendental_iff_injective.mp (show Transcendental K (RatFunc.X : RatFunc K)⁻¹ by
          change ¬ IsAlgebraic K (RatFunc.X : RatFunc K)⁻¹
          rw [IsAlgebraic.inv_iff]; exact RatFunc.transcendental_X))

def chart (a : K) := (finitePoint a).comp (reciprocal K)

end

end Lax641446.TowerParameter
end

-- Lax641446.TowerPoints
section
namespace Lax641446.TowerPoints

open scoped Classical BigOperators

noncomputable section

variable (K : Type) [Field K] [Fintype K] [CharP K 2]

def trace (s : ℕ) : K →+ K := (iterateFrobenius K 2 s).toAddMonoidHom + AddMonoidHom.id K

def rhs (s : ℕ) (x : K) := x^(2^s+1) / trace K s x

def good (s : ℕ) := Finset.univ.filter (fun x : K => trace K s x ≠ 0)

def successors (s : ℕ) (x : K) := Finset.univ.filter (fun y : K => trace K s y=rhs K s x)

/-- Tuples list the most recent coordinate first. Level zero is the base field coordinate. -/
def tuples (s : ℕ) : ℕ → Finset (List K)
  | 0 => (good K s).image (fun x => [x])
  | n+1 => (tuples s n).biUnion (fun xs => (successors K s (xs.headD 0)).image (fun y => y::xs))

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

axiom atlas [CharP k 2] [IsAlgClosed k] (s : ℕ) (positive : 0<s) (size : Fintype.card F=(2^s)^2)
    (n : ℕ) (L : Level k (2^s) n) (liftable : AllowsEvaluation L) :
    let A := Bases F s
    let P := Points (2^s) n
    ∃ (w : A → P → Fin (n+1) → F) (z : A → P → Fin (n+1) → PowerSeries k)
      (v : A → P → L.F →+* LaurentSeries k),
      Function.Injective (fun t : A × P => List.ofFn (w t.1 t.2)) ∧
      Finset.univ.image (fun t : A × P => List.ofFn (w t.1 t.2))=Lax641446.TowerPoints.tuples F s n ∧
      (∀ a u, w a u (Fin.last n)=(a:F)) ∧
      (∀ a u i, (z a u i).constantCoeff=algebraMap F k (w a u i) ∧ v a u (L.x i)=incl k (z a u i)) ∧
      (∀ a u c, v a u (algebraMap (RatFunc k) L.F c)=chart k (algebraMap F k a.val) c) ∧
      ∀ a t, finitePoint (algebraMap F k a.val) (reciprocal k (Algebra.norm (RatFunc k) t))=∏ u, v a u t

end

end Lax641446.TowerRationalFiber
end

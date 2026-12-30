-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.RingTheory.Algebraic.Basic
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.Tactic

-- Lax641446.EvaluationPencil
section
namespace Lax641446.EvaluationPencil
end Lax641446.EvaluationPencil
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

-- Lax641446.TowerNormControl
section
namespace Lax641446.TowerNormControl

open Polynomial Lax641446.TowerIntegral Lax641446.TowerNormPolynomial Lax641446.EvaluationPencil

open scoped BigOperators Classical

noncomputable section

variable {K k : Type} [Field K] [Field k] [Algebra K k]

/-- The expansion in the inverse rational variable uses the reduced numerator and denominator. -/
def infinityValue {k : Type} [Field k] (f : RatFunc k) : LaurentSeries k :=
  let J := incl k
  let t := J PowerSeries.X
  f.num.eval₂ (J.comp PowerSeries.C) t⁻¹ / f.denom.eval₂ (J.comp PowerSeries.C) t⁻¹

end

end Lax641446.TowerNormControl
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

open scoped RatFunc in
def atInfinity : RatFunc K →+* LaurentSeries K := algebraMap _ _

axiom expansions (a : K) (f : RatFunc K) :
    chart K a RatFunc.X⁻¹ = incl K (PowerSeries.C a + PowerSeries.X) ∧
    (∀ c : K, chart K a (algebraMap K (RatFunc K) c)=incl K (PowerSeries.C c)) ∧
    atInfinity K f=Lax641446.TowerNormControl.infinityValue (reciprocal K f)

end

end Lax641446.TowerParameter
end

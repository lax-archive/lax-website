-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.Tactic

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights
end Lax641446.FiniteWeights
end

-- Lax641446.EvaluationPencil
section
namespace Lax641446.EvaluationPencil

open Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {m : ℕ}

def squareSpace (L : Submodule K (Fin m → K)) := Submodule.span K {w | ∃ f∈L, ∃ g∈L, w=f*g}

/-- The norm polynomial counts vanishing branches above each base value with multiplicity. -/
def NormControl (L : Submodule K (Fin m → K)) (rate : ℝ) : Prop :=
  ∃ base : Fin m → K, ∀ g ∈ squareSpace L, g ≠ 0 → ∃ p : Polynomial K, p ≠ 0 ∧
    (p.natDegree:ℝ) ≤ rate*m ∧ ∀ a : K,
    ((Finset.univ.filter (fun j => g j = 0)).val.map base).count a ≤ p.rootMultiplicity a

end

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

axiom control [IsAlgClosed k] {m : ℕ} (L : Submodule K (Fin m → K)) (base : Fin m → K)
    (D : ℕ) (rate : ℝ) (budget : (D:ℝ)≤rate*m)
    (localNorms : ∀ g∈squareSpace L, g≠0 → ∃ f : RatFunc k, f≠0 ∧
      (∀ b, finitePoint b f∈Set.range (incl k)) ∧
      ((incl k PowerSeries.X)^D*infinityValue f∈Set.range (incl k)) ∧
      ∀ b∈Set.range base, ∃ u : Fin m → PowerSeries k,
        finitePoint (algebraMap K k b) f=incl k (∏ i,u i) ∧
        ∀ i, base i=b → g i=0 → (u i).constantCoeff=0) :
    NormControl L rate

end

end Lax641446.TowerNormControl
end

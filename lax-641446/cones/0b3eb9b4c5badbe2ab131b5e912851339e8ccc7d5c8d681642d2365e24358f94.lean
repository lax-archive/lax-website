-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Polynomial.DegreeLT
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral
end Lax641446.TowerIntegral
end

-- Lax641446.TowerAmbient
section
namespace Lax641446.TowerAmbient

open Polynomial Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

abbrev Num (A : Finset K) (H : ℕ) := degreeLT K ((A.card+1)*H+1)

def denominator (A : Finset K) (H : ℕ) : Polynomial K := ∏ a∈A,(X-C a)^H

def value {F : Type} [Field F] (ι : K →+* F) (v : F) (A : Finset K) (H : ℕ) (p : Num A H) : F :=
  (p:Polynomial K).eval₂ ι v / (denominator A H).eval₂ ι v

def coordinates (N : ℕ) (A : Finset K) (H : ℕ) : (Fin N → Num A H) →ₗ[K] (Fin N → RatFunc K) where
  toFun P i := value (algebraMap K (RatFunc K)) RatFunc.X⁻¹ A H (P i)
  map_add' P Q := by ext i; simp [value,eval₂_add,add_div]
  map_smul' c P := by
    ext i
    let v := (RatFunc.X : RatFunc K)⁻¹
    let d := aeval v (denominator A H)
    change aeval v (c • (P i : Polynomial K))/d=c • (aeval v (P i : Polynomial K)/d)
    rw [map_smul,Algebra.smul_def,Algebra.smul_def,mul_div_assoc]

axiom ambient (N : ℕ) (A : Finset K) (H : ℕ) : Function.Injective (coordinates N A H) ∧
  Module.finrank K (LinearMap.range (coordinates N A H))=N*((A.card+1)*H+1)

end

end Lax641446.TowerAmbient
end

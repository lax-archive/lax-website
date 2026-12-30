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

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

end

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

axiom finite_place (A : Finset K) (H : ℕ) (a : K) (p : Num A H) :
    let J := incl K
    let v := J (PowerSeries.C a + PowerSeries.X)
    (J PowerSeries.X)^(if a∈A then H else 0) * value (J.comp PowerSeries.C) v A H p ∈ Set.range J

end

end Lax641446.TowerAmbient
end

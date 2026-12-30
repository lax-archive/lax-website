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

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral
end Lax641446.TowerIntegral
end

-- Lax641446.TowerNormPolynomial
section
namespace Lax641446.TowerNormPolynomial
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

open scoped RatFunc in
def atInfinity : RatFunc K →+* LaurentSeries K := algebraMap _ _

end

end Lax641446.TowerParameter
end

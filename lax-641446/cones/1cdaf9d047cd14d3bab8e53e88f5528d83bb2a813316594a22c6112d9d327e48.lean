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

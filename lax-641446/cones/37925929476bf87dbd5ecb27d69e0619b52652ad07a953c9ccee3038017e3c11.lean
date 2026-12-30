-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.IntegralClosure.Algebra.Basic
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

-- Lax641446.TowerIntegralCriterion
section
namespace Lax641446.TowerIntegralCriterion

open Lax641446.TowerIntegral Module

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

axiom branch {E I : Type} [Field E] [Fintype I] [Algebra (LaurentSeries K) E]
    [Algebra (PowerSeries K) E] [IsScalarTower (PowerSeries K) (LaurentSeries K) E]
    (b : Basis I (LaurentSeries K) E) (e : E ≃+* LaurentSeries K)
    (coordinates : ∀ x, e x∈Set.range (incl K) ↔ ∀ i, b.repr x i∈Set.range (incl K))
    (norm : ∀ x : E, x≠0 → (Algebra.norm (LaurentSeries K) x).order=(e x).order) (x : E) :
    IsIntegral (PowerSeries K) x ↔ e x∈Set.range (incl K)

end

end Lax641446.TowerIntegralCriterion
end

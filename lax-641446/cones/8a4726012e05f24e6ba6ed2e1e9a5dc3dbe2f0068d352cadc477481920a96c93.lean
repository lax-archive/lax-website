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
end Lax641446.TowerIntegral
end

-- Lax641446.TowerIntegralCriterion
section
namespace Lax641446.TowerIntegralCriterion

open Lax641446.TowerIntegral Module

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

axiom product {R I : Type} [CommRing R] [Fintype I] (S : I → Type) [∀ i, CommRing (S i)]
    [∀ i, Algebra R (S i)] (x : ∀ i,S i) : IsIntegral R x ↔ ∀ i,IsIntegral R (x i)

end

end Lax641446.TowerIntegralCriterion
end

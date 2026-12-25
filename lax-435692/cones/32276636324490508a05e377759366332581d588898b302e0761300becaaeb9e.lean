-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Computability.Partrec
import Mathlib.Computability.Primrec.Basic
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.IsPrimary
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.Length
import Mathlib.RingTheory.Localization.AtPrime.Basic
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.Tactic.Ring

-- Lax435692.Hermite
section
namespace Lax435692.Hermite
end Lax435692.Hermite
end

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation

open Set Hermite

variable {K : Type*} [NontriviallyNormedField K]

def ZerosLE (f : K → K) (U : Set K) (B : ℝ) : Prop :=
  ∀ s : Finset K, (s : Set K) ⊆ U →
    ((∑ z ∈ s, (analyticOrderAt f z).toNat : ℕ) : ℝ) ≤ B

end Lax435692.ScalarEquation
end

-- Lax435692.RationalSystem
section
namespace Lax435692.RationalSystem
end Lax435692.RationalSystem
end

-- Lax435692.Growth
section
namespace Lax435692.Growth
end Lax435692.Growth
end

-- Lax435692.ConvexDomains
section
namespace Lax435692.ConvexDomains

open Growth RationalSystem ScalarEquation

axiom grid {R H b : ℝ} (hr : 1 ≤ R) (hh : 1 ≤ H) (hb : 0 ≤ b)
    {U : Set ℂ} (hu : ∀ z ∈ U, ‖z‖ < R) {f : ℂ → ℂ}
    (h : ∀ t : ℂ, ZerosLE f (U ∩ Metric.ball t (1/(8*H))) b) :
    ZerosLE f U ((65 * R * H)^2 * b)

end Lax435692.ConvexDomains
end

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

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation
end Lax435692.ScalarEquation
end

-- Lax435692.RationalSystem
section
namespace Lax435692.RationalSystem

open MvPolynomial

abbrev Param (n d m : ℕ) := (Fin (d+1) × Fin n × Fin n) ⊕ Fin m

variable {n d m : ℕ}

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

def Admissible {n d m : ℕ} (a : Param n d m → ℂ) (R : ℝ) (U : Set ℂ) : Prop :=
  IsOpen U ∧ Convex ℝ U ∧ ∀ z ∈ U, ‖z‖ < R ∧ ∀ j, 1/R < ‖z-a (.inr j)‖

end Lax435692.ConvexDomains
end

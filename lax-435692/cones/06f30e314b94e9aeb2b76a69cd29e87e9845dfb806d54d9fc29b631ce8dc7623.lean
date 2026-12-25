-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives
end Lax435692.Derivatives
end

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative

open MvPolynomial Derivatives

abbrev Poly (K : Type*) [CommRing K] (n : ℕ) := MvPolynomial (Fin n) K

variable {K : Type*} [CommRing K] {n : ℕ}

end Lax435692.LieDerivative
end

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory
end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal

open LieDerivative Derivatives Trajectory MvPolynomial

abbrev Exponents (n d : ℕ) := {e : Fin (n+1) →₀ ℕ // e.degree ≤ d}

abbrev Param (n d : ℕ) := Option (Fin (n+1) × Exponents n d)

abbrev Coeffs (K : Type*) [CommRing K] (n d : ℕ) := MvPolynomial (Param n d) K

abbrev Family (K : Type*) [CommRing K] (n d : ℕ) := Poly (Coeffs K n d) (n+1)

variable {K : Type*} [NontriviallyNormedField K] {n d : ℕ}

universe u

end Lax435692.Universal
end

-- Lax435692.CoefficientBounds
section
namespace Lax435692.CoefficientBounds

open Trajectory Universal MvPolynomial

variable {n d : ℕ}

noncomputable def mass {K σ : Type*} [NontriviallyNormedField K] (q : MvPolynomial σ K) : ℝ :=
  ∑ e ∈ q.support, ‖coeff e q‖

noncomputable def size {K : Type*} [NontriviallyNormedField K] (q : Family K n d) : ℝ :=
  ∑ e ∈ q.support, mass (coeff e q)

end Lax435692.CoefficientBounds
end

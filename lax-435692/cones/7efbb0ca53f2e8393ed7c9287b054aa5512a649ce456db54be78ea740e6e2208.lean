-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.MinimalPrime.Noetherian
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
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

-- Lax435692.Dimension
section
namespace Lax435692.Dimension

open LieDerivative

abbrev RingN (n : ℕ) := Poly ℂ n

abbrev Spec (n : ℕ) := PrimeSpectrum (RingN n)

variable {n : ℕ}

noncomputable def primeDim (P : Spec n) : ℕ := (Order.coheight P).toNat + 1

noncomputable def dim (I : Ideal (RingN n)) : ℕ :=
  sSup (insert 0 {m | ∃ P : Spec n, I ≤ P.asIdeal ∧ primeDim P = m})

end Lax435692.Dimension
end

-- Lax435692.ComponentCounts
section
namespace Lax435692.ComponentCounts

open Dimension

variable {n : ℕ}

noncomputable def components (I : Ideal (RingN n)) (k : ℕ) :=
  (Ideal.finite_minimalPrimes_of_isNoetherianRing _ I).toFinset.filter
    (fun P => dim P = k+1)

/-- Proposition 1 (§3.2). Lexicographic descent of component counts. -/
axiom proposition_1_descent {I J : Ideal (RingN n)} (hi : I.IsRadical) (h : I < J) :
    ∃ k ≤ n, (components J k).card < (components I k).card ∧
      ∀ r > k, (components J r).card = (components I r).card

end Lax435692.ComponentCounts
end

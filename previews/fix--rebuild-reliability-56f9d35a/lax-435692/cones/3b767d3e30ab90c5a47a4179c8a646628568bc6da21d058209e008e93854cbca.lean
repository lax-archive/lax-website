-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.IsPrimary
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.Length
import Mathlib.RingTheory.Localization.AtPrime.Basic
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Nullstellensatz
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

end Lax435692.Dimension
end

-- Lax435692.Bezout
section
namespace Lax435692.Bezout

open MvPolynomial Dimension

variable {n : ℕ}

/-- Lemma 3 (§3.1). Heintz’s bound on irreducible components. -/
axiom lemma_3_components {D : ℕ} (hD : 1 ≤ D) (s : Set (RingN n))
    (h : ∀ p ∈ s, p.totalDegree ≤ D) :
    ∃ T : Finset (Spec n),
      vanishingIdeal ℂ (zeroLocus ℂ (Ideal.span s)) = T.inf PrimeSpectrum.asIdeal ∧
      T.card ≤ D^n ∧
      ∀ k ≤ n, (T.filter fun P => n + 1 ≤ primeDim P + k).card ≤ D^k

end Lax435692.Bezout
end

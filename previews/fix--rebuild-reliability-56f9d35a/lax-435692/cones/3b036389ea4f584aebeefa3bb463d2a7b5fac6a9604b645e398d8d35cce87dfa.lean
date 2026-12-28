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

end Lax435692.Dimension
end

-- Lax435692.Multiplicity
section
namespace Lax435692.Multiplicity

open Dimension

variable {n : ℕ}

noncomputable abbrev stalk (P : Spec n) (I : Ideal (RingN n)) :=
  I.map (algebraMap (RingN n) (Localization.AtPrime P.asIdeal))

noncomputable def lengthAt (P : Spec n) (I : Ideal (RingN n)) : ℕ∞ :=
  Order.coheight (stalk P I)

noncomputable def component (I : Ideal (RingN n)) (P : Spec n) :=
  (stalk P I).comap (algebraMap (RingN n) (Localization.AtPrime P.asIdeal))

/-- Lemma 6 (§4.1). Chain length bounded by the initial sum of multiplicities. -/
axiom lemma_6_homogeneous (I : ℕ → Ideal (RingN n)) (s : Finset (Spec n)) (l : ℕ)
    (h : ∀ j < l, I j < I (j+1))
    (hs : ∀ j ≤ l, I j = s.inf (fun P => component (I j) P)) :
    (l : ℕ∞) ≤ ∑ P ∈ s, lengthAt P (I 0)

end Lax435692.Multiplicity
end

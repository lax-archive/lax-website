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

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

abbrev ratio (I : ℕ → Ideal R) (k : ℕ) : Ideal R :=
  (I k).colon (I (k + 1) : Set R)

end Lax435692.IdealChain
end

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

-- Lax435692.Multiplicity
section
namespace Lax435692.Multiplicity

open Dimension

variable {n : ℕ}

noncomputable abbrev stalk (P : Spec n) (I : Ideal (RingN n)) :=
  I.map (algebraMap (RingN n) (Localization.AtPrime P.asIdeal))

noncomputable def lengthAt (P : Spec n) (I : Ideal (RingN n)) : ℕ∞ :=
  Order.coheight (stalk P I)

def Decomposes (I : Ideal (RingN n)) (s : Finset (Spec n))
    (Q : Spec n → Ideal (RingN n)) : Prop :=
  I = s.inf Q ∧ ∀ P ∈ s, (Q P).IsPrimary ∧ (Q P).radical = P.asIdeal

def HasMultiplicityBound (I : Ideal (RingN n)) (b : ℕ) : Prop :=
  ∃ s Q, Decomposes I s Q ∧ ∑ P ∈ s, lengthAt P (Q P) ≤ b

end Lax435692.Multiplicity
end

-- Lax435692.ConstantDimension
section
namespace Lax435692.ConstantDimension

open Dimension Multiplicity IdealChain

variable {n : ℕ}

axiom block_bound {I : ℕ → Ideal (RingN n)} {m l b : ℕ} (h : Monotone I)
    (hm : 0 < m) (hd : ∀ j < l, dim (ratio I j) = m)
    (hb : HasMultiplicityBound (I 0) b) : l ≤ b

end Lax435692.ConstantDimension
end

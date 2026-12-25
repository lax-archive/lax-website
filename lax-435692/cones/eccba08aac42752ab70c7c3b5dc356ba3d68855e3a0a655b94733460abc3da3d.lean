-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.Monad
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Iterate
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

noncomputable def dim (I : Ideal (RingN n)) : ℕ :=
  sSup (insert 0 {m | ∃ P : Spec n, I ≤ P.asIdeal ∧ primeDim P = m})

end Lax435692.Dimension
end

-- Lax435692.PolynomialMap
section
namespace Lax435692.PolynomialMap

open Dimension LieDerivative MvPolynomial

variable {K : Type*} [CommRing K] {n : ℕ}

def LocallyClosedSet (X : Set (Fin n → ℂ)) : Prop :=
  ∃ I J : Ideal (RingN n), X = zeroLocus ℂ I \ zeroLocus ℂ J

def PreservesDimension (P : (Fin n → ℂ) → Fin n → ℂ) : Prop :=
  ∀ X Y, LocallyClosedSet X → LocallyClosedSet Y → P '' X ⊆ Y →
    dim (vanishingIdeal ℂ X) ≤ dim (vanishingIdeal ℂ Y)

end Lax435692.PolynomialMap
end

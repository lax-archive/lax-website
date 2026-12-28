-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Computability.Primrec.Basic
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
import Mathlib.Tactic.Ring

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

noncomputable def chain (p : ℕ → R) (k : ℕ) : Ideal R :=
  Ideal.span (Set.range fun i : Fin (k + 1) => p i)

def StableFrom (I : ℕ → Ideal R) (k : ℕ) : Prop :=
  ∀ j, k ≤ j → I j = I k

def LengthLE (I : ℕ → Ideal R) (b : ℕ) : Prop :=
  ∃ k, k + 1 ≤ b ∧ StableFrom I k

end Lax435692.IdealChain
end

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives

open IdealChain

variable {K R : Type*} [CommRing K] [CommRing R] [Algebra K R]

def jets (D : Derivation K R R) (p : R) (k : ℕ) : R := D^[k] p

end Lax435692.Derivatives
end

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative

open MvPolynomial Derivatives

abbrev Poly (K : Type*) [CommRing K] (n : ℕ) := MvPolynomial (Fin n) K

variable {K : Type*} [CommRing K] {n : ℕ}

noncomputable def lie (v : Fin n → Poly K n) : Derivation K (Poly K n) (Poly K n) :=
  mkDerivation K v

end Lax435692.LieDerivative
end

-- Lax435692.Dimension
section
namespace Lax435692.Dimension

open LieDerivative

abbrev RingN (n : ℕ) := Poly ℂ n

variable {n : ℕ}

end Lax435692.Dimension
end

-- Lax435692.DerivativeBound
section
namespace Lax435692.DerivativeBound

open Dimension IdealChain Derivatives LieDerivative

/-- Theorem 4 (§1.4). Length of the Lie derivative chain and bound (1.9). -/
axiom theorem_4_length_bound : ∃ (B : ℕ → ℕ → ℕ) (C : ℕ), Primrec₂ B ∧
    (∀ n d, 2 ≤ n → 2 ≤ d → B n d ≤ d ^ (n ^ (C * n^2))) ∧
    ∀ {n d : ℕ} (v : Fin n → RingN n) (p : RingN n),
      (∀ i, (v i).totalDegree ≤ d + 1) → p.totalDegree ≤ d →
        LengthLE (chain (jets (lie v) p)) (B n d)

end Lax435692.DerivativeBound
end

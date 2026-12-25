-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.Monad
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Iterate
import Mathlib.Order.WellFounded
import Mathlib.Order.WellQuasiOrder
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

-- Lax435692.Escape
section
namespace Lax435692.Escape
end Lax435692.Escape
end

-- Lax435692.PolynomialMap
section
namespace Lax435692.PolynomialMap
end Lax435692.PolynomialMap
end

-- Lax435692.Search
section
namespace Lax435692.Search

abbrev Word (n : ℕ) := Fin n → ℕ

variable {n : ℕ}

def extendible (φ : ℕ → ℕ) : ℕ → ℕ → List (Word n) → Bool
  | 0, _, _ => true
  | l + 1, t, xs =>
    decide (∃ v : Fin n → Fin (φ t + 1),
      (∀ w ∈ xs, ¬ ∀ i, w i ≤ (v i).val) ∧
        extendible φ l (t + 1) ((fun i => (v i).val) :: xs) = true)

def exhausted (n : ℕ) (φ : ℕ → ℕ) (l : ℕ) : Prop :=
  extendible (n := n) φ l 1 [] = false

end Lax435692.Search
end

-- Lax435692.SearchBounds
section
namespace Lax435692.SearchBounds

open LieDerivative Derivatives IdealChain PolynomialMap Search Escape

variable {K : Type*} [Field K] {n d l : ℕ}

axiom derivative (h : exhausted n (fun i => (i+1)*d) l)
    (v : Fin n → Poly K n) (p : Poly K n) (hv : ∀ i, (v i).totalDegree ≤ d+1)
    (hp : p.totalDegree ≤ d) : LengthLE (chain (jets (lie v) p)) l

end Lax435692.SearchBounds
end

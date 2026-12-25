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
end Lax435692.Dimension
end

-- Lax435692.Escape
section
namespace Lax435692.Escape

variable {α : Type*} (P : α → α) (H : Set α)

def locus (k : ℕ) : Set α := {x | ∀ i ≤ k, P^[i] x ∈ H}

def Stays (k : ℕ) : Prop :=
  ∀ x ∈ locus P H k, ∀ i : ℕ, P^[i] x ∈ H

end Lax435692.Escape
end

-- Lax435692.PolynomialMap
section
namespace Lax435692.PolynomialMap

open Dimension LieDerivative MvPolynomial

variable {K : Type*} [CommRing K] {n : ℕ}

noncomputable def act (v : Fin n → Poly K n) (x : Fin n → K) : Fin n → K :=
  fun i => eval x (v i)

def surface (p : Poly K n) := {x : Fin n → K | eval x p = 0}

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

axiom orbit (h : exhausted n (fun i => d^(i+1)) l)
    (v : Fin n → Poly K n) (p : Poly K n) (hv : ∀ i, (v i).totalDegree ≤ d)
    (hp : p.totalDegree ≤ d) : Stays (act v) (surface p) l

end Lax435692.SearchBounds
end

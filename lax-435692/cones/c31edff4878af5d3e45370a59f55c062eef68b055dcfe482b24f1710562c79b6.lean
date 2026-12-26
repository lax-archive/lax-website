-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Order.WellFounded
import Mathlib.Order.WellQuasiOrder
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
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

-- Lax435692.Seidenberg
section
namespace Lax435692.Seidenberg

open Search IdealChain LieDerivative

variable {n : ℕ}

def commonZeros (p : ℕ → Poly ℂ n) (k : ℕ) : Set (Fin n → ℂ) :=
  {x | ∀ i ≤ k, MvPolynomial.eval x (p i) = 0}

/-- Theorem 6 (§3.2). Seidenberg’s bound for descending chains of varieties. -/
axiom theorem_6_varieties (p : ℕ → Poly ℂ n) (φ : ℕ → ℕ)
    (hp : ∀ i, (p i).totalDegree ≤ φ i) :
    ∃ l, exhausted n φ l ∧
      ∀ j, exhausted n φ j → ∃ k < j, commonZeros p k = commonZeros p (k + 1)

end Lax435692.Seidenberg
end

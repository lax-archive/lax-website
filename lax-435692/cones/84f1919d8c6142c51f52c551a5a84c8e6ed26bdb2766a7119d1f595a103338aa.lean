-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.RingTheory.PrincipalIdealDomain

-- Lax435692.Determinants
section
namespace Lax435692.Determinants

open Matrix

variable {R : Type*} [CommRing R] {n : ℕ}

def minors (s : Set (Fin n → R)) (r : ℕ) : Ideal R :=
  Ideal.span {a | ∃ (i : Fin r → Fin n) (c : Fin r → Fin n → R),
    (∀ j, c j ∈ s) ∧ (Matrix.of fun p q => c q (i p)).det = a}

/-- Lemma 10 (§B.3). Solvability of (B.7) by determinantal ideals. -/
axiom lemma_10_criterion [IsDomain R] [IsPrincipalIdealRing R] {l : ℕ}
    (c : Fin l → Fin n → R) (b : Fin n → R) :
    (∃ x : Fin l → R, ∑ j, x j • c j = b) ↔
      ∀ r, 1 ≤ r → r ≤ n →
        minors (insert b (Set.range c)) r = minors (Set.range c) r

end Lax435692.Determinants
end

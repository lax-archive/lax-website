-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.PDeriv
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

end Lax435692.Determinants
end

-- Lax435692.Columns
section
namespace Lax435692.Columns

open MvPolynomial

variable {R : Type*} [CommRing R] {n l : ℕ}

noncomputable def form (b : Fin n → R) : MvPolynomial (Fin n) R := ∑ i, C (b i) * X i

axiom stabilization [IsDomain R] [IsPrincipalIdealRing R] (c : Fin l → Fin n → R)
    (b : Fin n → R) :
    form b ∈ Ideal.span (Set.range fun j => form (c j)) ↔
      ∀ r, 1 ≤ r → r ≤ n →
        Determinants.minors (insert b (Set.range c)) r = Determinants.minors (Set.range c) r

end Lax435692.Columns
end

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

end Lax435692.Determinants
end

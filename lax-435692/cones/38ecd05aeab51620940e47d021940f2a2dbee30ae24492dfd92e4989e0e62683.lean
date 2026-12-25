-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.RingTheory.PrincipalIdealDomain

-- Lax435692.Columns
section
namespace Lax435692.Columns

open MvPolynomial

variable {R : Type*} [CommRing R] {n l : ℕ}

noncomputable def form (b : Fin n → R) : MvPolynomial (Fin n) R := ∑ i, C (b i) * X i

end Lax435692.Columns
end

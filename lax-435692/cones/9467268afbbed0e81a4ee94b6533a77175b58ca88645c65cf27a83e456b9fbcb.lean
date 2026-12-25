-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Nat.Factorial.Basic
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

-- Lax435692.LinearForms
section
namespace Lax435692.LinearForms

open LieDerivative IdealChain

variable {n : ℕ}

noncomputable def term (i : Fin n) (j : ℕ) : Fin (n+1) →₀ ℕ :=
  Finsupp.single 0 j + Finsupp.single i.succ 1

def IsForm (p : Poly ℂ (n+1)) (D : ℕ) :=
  ∀ s ∈ p.support, ∃ i : Fin n, ∃ j ≤ D, s = term i j

end Lax435692.LinearForms
end

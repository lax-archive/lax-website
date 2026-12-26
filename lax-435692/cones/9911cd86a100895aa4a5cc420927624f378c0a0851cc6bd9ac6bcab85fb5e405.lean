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

variable {R : Type*} [CommRing R]

noncomputable def chain (p : ℕ → R) (k : ℕ) : Ideal R :=
  Ideal.span (Set.range fun i : Fin (k + 1) => p i)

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

def bound (n d : ℕ) := ∑ i ∈ Finset.range n, (d+1)^(i+1)

/-- Proposition 2 (§B.3). Geometric sum bound for the first equality. -/
axiom proposition_2_first {d : ℕ} (p : ℕ → Poly ℂ (n+1)) (h0 : p 0 ≠ 0)
    (hp : ∀ i, IsForm (p i) ((i+1)*d)) :
    ∃ k, k+1 ≤ bound n d ∧ chain p k = chain p (k+1)

end Lax435692.LinearForms
end

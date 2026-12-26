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

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative
end Lax435692.LieDerivative
end

-- Lax435692.LinearForms
section
namespace Lax435692.LinearForms

open LieDerivative IdealChain

variable {n : ℕ}

def bound (n d : ℕ) := ∑ i ∈ Finset.range n, (d+1)^(i+1)

/-- Proposition 2 (§B.3). Factorial estimate for the geometric sum. -/
axiom proposition_2_factorial {d : ℕ} (hd : 1 ≤ d) : bound n d ≤ (n+1).factorial * d^n

end Lax435692.LinearForms
end

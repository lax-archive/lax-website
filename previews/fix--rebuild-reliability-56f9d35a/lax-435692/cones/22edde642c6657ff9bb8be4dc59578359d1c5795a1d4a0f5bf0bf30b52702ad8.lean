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

end Lax435692.LinearForms
end

-- Lax435692.DescendingPowers
section
namespace Lax435692.DescendingPowers

axiom count {n d l : ℕ} (coord : Fin l → Fin n) (e : Fin l → ℕ)
    (hdeg : ∀ k, e k ≤ (k.val+1)*d)
    (hdec : ∀ i j, i < j → coord i = coord j → e j < e i) :
    l ≤ LinearForms.bound n d

end Lax435692.DescendingPowers
end

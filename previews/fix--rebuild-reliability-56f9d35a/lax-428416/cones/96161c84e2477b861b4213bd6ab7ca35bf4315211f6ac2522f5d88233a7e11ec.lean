-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData

open Trajectory

open scoped BigOperators

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def bound (n p q : ℕ) : ℕ :=
  2 ^ (2 * n - 1) * ∑ j ∈ Finset.range n, (p + j * (q - 1)) ^ (2 * n)

end Lax428416.PolynomialData
end

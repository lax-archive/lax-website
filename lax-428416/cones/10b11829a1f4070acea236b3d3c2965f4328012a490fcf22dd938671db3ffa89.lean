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
end Lax428416.PolynomialData
end

-- Lax428416.IsolatedZeros
section
namespace Lax428416.IsolatedZeros

open Trajectory PolynomialData Filter

open scoped Topology BigOperators

def cluster (g : ℕ → ℂ → ℂ) (M : ℕ) : Prop :=
  ∀ r : ℝ, 0 < r → ∃ᶠ ν in atTop, ∃ s : Finset ℂ,
    (∀ z ∈ s, ‖z‖ < r ∧ g ν z = 0 ∧ analyticOrderAt (g ν) z ≠ ⊤) ∧
    M ≤ ∑ z ∈ s, (analyticOrderAt (g ν) z).toNat

end Lax428416.IsolatedZeros
end

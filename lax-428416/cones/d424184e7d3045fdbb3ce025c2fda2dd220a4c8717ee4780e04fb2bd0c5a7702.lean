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

-- Lax428416.UniformZeros
section
namespace Lax428416.UniformZeros

open Trajectory PolynomialData

axiom of_order {E : Type*} [AddCommGroup E] [Module ℂ E] [FiniteDimensional ℂ E]
    {B : ℕ}
    (L : E →ₗ[ℂ] (ℂ → ℂ)) (hL : ∀ v, AnalyticAt ℂ (L v) 0)
    (hb : ∀ (w : E) (μ : ℕ), analyticOrderAt (L w) 0 = μ → μ ≤ B) :
    ∃ r : ℝ, 0 < r ∧ ∀ (w : E) (s : Finset ℂ), (∀ z ∈ s, ‖z‖ < r) →
      ∑ z ∈ s, (analyticOrderAt (L w) z).toNat ≤ B

end Lax428416.UniformZeros
end

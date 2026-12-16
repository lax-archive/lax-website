-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

-- Lax428416.Rouche
section
namespace Lax428416.Rouche

open Filter

open scoped Topology

axiom localBound {T : Type*} [TopologicalSpace T] (f : T → ℂ → ℂ) (a : T) {μ : ℕ}
    (hord : analyticOrderAt (f a) 0 = μ)
    (han : ∀ᶠ z in 𝓝 (0 : ℂ), ∀ b, AnalyticAt ℂ (f b) z)
    (hc : ∀ᶠ z in 𝓝 (0 : ℂ), ContinuousAt (Function.uncurry f) (a, z)) :
    ∃ r : ℝ, 0 < r ∧ ∀ᶠ b in 𝓝 a, ∀ s : Finset ℂ, (∀ z ∈ s, ‖z‖ < r) →
      ∑ z ∈ s, (analyticOrderAt (f b) z).toNat ≤ μ

end Lax428416.Rouche
end

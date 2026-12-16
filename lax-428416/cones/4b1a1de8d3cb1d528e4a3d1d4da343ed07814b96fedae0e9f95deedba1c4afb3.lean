-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def IsTrajectory (ξ : Point 𝕜 n → Point 𝕜 n) (γ : 𝕜 → Point 𝕜 n) : Prop :=
  γ 0 = 0 ∧ AnalyticAt 𝕜 γ 0 ∧ ∀ᶠ t in 𝓝 0, HasDerivAt γ (ξ (γ t)) t

end Lax428416.Trajectory
end

-- Lax428416.AnalyticFlow
section
namespace Lax428416.AnalyticFlow

open Trajectory

axiom existsTrajectory {n : ℕ} (ξ : Point ℂ n → Point ℂ n) (hξ : AnalyticAt ℂ ξ 0) :
    ∃ γ : ℂ → Point ℂ n, IsTrajectory ξ γ

end Lax428416.AnalyticFlow
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube

open Trajectory MilnorFiber Set Metric Filter

open scoped Topology

axiom transverse_band {n : ℕ} (S : Set (Point ℂ n × ℂ))
    (V : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)) (r : ℝ)
    (h : ∀ x : Point ℂ n, ‖x‖ = r → (x, (0 : ℂ)) ∈ closure S →
      ∃ v : Point ℂ n, inner ℝ x v ≠ 0 ∧ ∀ W ∈ 𝓝 v,
        ∀ᶠ p in 𝓝[S] (x, (0 : ℂ)), ∃ w ∈ V p, w ∈ W) :
    ∃ l u η : ℝ, r ∈ Ioo l u ∧ 0 < η ∧ ∀ p ∈ S, ‖p.1‖ ∈ Ioo l u →
      ‖p.2‖ < η → ∃ w ∈ V p, inner ℝ p.1 w ≠ 0

end Lax428416.MilnorTube
end

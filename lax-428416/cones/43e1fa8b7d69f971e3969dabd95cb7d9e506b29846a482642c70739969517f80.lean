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
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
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

-- Lax428416.TangentLimits
section
namespace Lax428416.TangentLimits

open Trajectory Set Filter Metric

open scoped Topology

axiom whitney_secants {n : ℕ} (S : Set (Point ℂ n)) (T : Point ℂ n → Submodule ℝ (Point ℂ n))
    (h : ∀ (x : ℕ → Point ℂ n), (∀ i, x i ∈ S) → Tendsto x atTop (𝓝 0) →
      ∀ (v : Point ℂ n) (P : Point ℂ n →L[ℝ] Point ℂ n),
        Tendsto (fun i => ‖x i‖⁻¹ • x i) atTop (𝓝 v) →
        Tendsto (fun i => (T (x i)).starProjection) atTop (𝓝 P) → P v = v) :
    Tendsto (fun x => Metric.infDist (‖x‖⁻¹ • x) (T x : Set (Point ℂ n))) (𝓝[S] 0) (𝓝 0)

end Lax428416.TangentLimits
end

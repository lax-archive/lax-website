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

axiom tube_submersion {n : ℕ} (K : Submodule ℝ (Point ℂ n)) (T : ℕ → Submodule ℝ (Point ℂ n))
    (ν : ℕ → Point ℂ n) (u : Point ℂ n) (hu : u ∈ Kᗮ) (unit : ‖u‖ = 1)
    (P : Point ℂ n →L[ℝ] Point ℂ n) (planes : Tendsto (fun i => (T i).starProjection) atTop (𝓝 P))
    (directions : Tendsto ν atTop (𝓝 u)) (whitneyA : ∀ a ∈ K, P a = a) (whitneyB : P u = u) :
    ∀ᶠ i in atTop, Function.Surjective (fun z : T i => (K.orthogonalProjectionOnto z.val, inner ℝ (ν i) z.val))

end Lax428416.TangentLimits
end

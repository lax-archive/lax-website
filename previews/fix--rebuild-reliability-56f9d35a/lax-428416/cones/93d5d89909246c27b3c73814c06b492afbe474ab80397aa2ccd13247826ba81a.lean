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

axiom vertical_limit_at_submersion {n : ℕ} (π : Point ℂ n →L[ℂ] ℂ) (T : ℕ → Submodule ℂ (Point ℂ n))
    (P : Point ℂ n →L[ℂ] Point ℂ n) (lim : Tendsto (fun i => (T i).starProjection) atTop (𝓝 P))
    (regular : ∃ v, π (P v) ≠ 0) (w : Point ℂ n) (fixed : P w = w) (vertical : π w = 0) :
    ∃ u : ℕ → Point ℂ n, Tendsto u atTop (𝓝 w) ∧ ∀ᶠ i in atTop, u i ∈ T i ∧ π (u i) = 0

end Lax428416.TangentLimits
end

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

axiom whitney_of_curve_selection {n : ℕ} (S : Set (Point ℂ n)) (T : Point ℂ n → Submodule ℝ (Point ℂ n))
    (selectArc : ∀ ε : ℝ, 0 < ε →
      0 ∈ closure {x ∈ S | ε ≤ infDist (NormedSpace.normalize x) (T x : Set (Point ℂ n))} →
      ∃ γ : ℝ → Point ℂ n, AnalyticAt ℝ γ 0 ∧ γ 0 = 0 ∧
        ∀ᶠ t in 𝓝[>] (0 : ℝ), γ t ∈ S ∧ deriv γ t ∈ T (γ t) ∧
          ε ≤ infDist (NormedSpace.normalize (γ t)) (T (γ t) : Set (Point ℂ n))) :
    Tendsto (fun x => infDist (NormedSpace.normalize x) (T x : Set (Point ℂ n))) (𝓝[S] 0) (𝓝 0)

end Lax428416.TangentLimits
end

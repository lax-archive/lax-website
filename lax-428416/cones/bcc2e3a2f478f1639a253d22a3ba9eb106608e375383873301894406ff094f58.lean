-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Instances.Sign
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

-- Lax428416.AnalyticCurveSelection
section
namespace Lax428416.AnalyticCurveSelection

open Set Filter

open scoped Topology

variable {E F : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- An analytic arc based at a point and entering a specified set on the
positive side. Applying this definition to a punctured set forces motion. -/
def HasAnalyticArcAt (s : Set E) (x : E) : Prop :=
  ∃ γ : ℝ → E, AnalyticAt ℝ γ 0 ∧ γ 0 = x ∧ ∀ᶠ t in 𝓝[>] (0 : ℝ), γ t ∈ s

axiom whitney_planes_of_analytic_arcs {n : ℕ} (S : Set (Trajectory.Point ℂ n))
    (T : Trajectory.Point ℂ n → Submodule ℝ (Trajectory.Point ℂ n))
    (tangents : ∀ x ∈ S, tangentConeAt ℝ S x ⊆ (T x : Set (Trajectory.Point ℂ n)))
    (select : ∀ ε : ℝ, 0 < ε →
      let B := {x ∈ S | ε ≤ Metric.infDist (NormedSpace.normalize x) (T x : Set (Trajectory.Point ℂ n))}
      0 ∈ closure B → HasAnalyticArcAt B 0)
    (x : ℕ → Trajectory.Point ℂ n) (inStratum : ∀ j, x j ∈ S) (hx : Tendsto x atTop (𝓝 0))
    (v : Trajectory.Point ℂ n) (P : Trajectory.Point ℂ n →L[ℝ] Trajectory.Point ℂ n)
    (sec : Tendsto (fun j => NormedSpace.normalize (x j)) atTop (𝓝 v))
    (planes : Tendsto (fun j => (T (x j)).starProjection) atTop (𝓝 P)) : P v = v

end Lax428416.AnalyticCurveSelection
end

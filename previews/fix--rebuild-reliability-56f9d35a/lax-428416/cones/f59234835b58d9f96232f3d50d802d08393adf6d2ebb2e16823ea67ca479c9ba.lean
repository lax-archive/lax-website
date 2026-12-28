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
import Mathlib.Analysis.InnerProductSpace.Adjoint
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

end Lax428416.AnalyticCurveSelection
end

-- Lax428416.NormalIncidence
section
namespace Lax428416.NormalIncidence

open Set Filter Metric Trajectory AnalyticCurveSelection

open scoped Topology

variable {E B : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup B] [InnerProductSpace ℝ B] [FiniteDimensional ℝ B]

def Incidence (S : Set E) (A : E → E →L[ℝ] B) (ε : ℝ) : Set (E × B) :=
  {p | let w := (A p.1).adjoint p.2
       p.1 ∈ S ∧ 0 < ‖p.1‖ ^ 2 ∧ ‖p.2‖ ^ 2 = 1 ∧ 0 < ‖w‖ ^ 2 ∧
         ε ^ 2 * ‖p.1‖ ^ 2 * ‖w‖ ^ 2 ≤ (inner ℝ p.1 w) ^ 2}

axiom whitney_of_normal_incidence {n : ℕ} (S : Set (Point ℂ n))
    (A : Point ℂ n → Point ℂ n →L[ℝ] B)
    (tangents : ∀ x ∈ S, tangentConeAt ℝ S x ⊆ ((A x).ker : Set (Point ℂ n)))
    (select : ∀ ε : ℝ, 0 < ε → ∀ u : B, ‖u‖ = 1 → (0,u) ∈ closure (Incidence S A ε) →
      HasAnalyticArcAt (Incidence S A ε) (0,u))
    (x : ℕ → Point ℂ n) (inStratum : ∀ i, x i ∈ S) (hx : Tendsto x atTop (𝓝 0))
    (v : Point ℂ n) (P : Point ℂ n →L[ℝ] Point ℂ n)
    (sec : Tendsto (fun j => NormedSpace.normalize (x j)) atTop (𝓝 v))
    (planes : Tendsto (fun j => (A (x j)).ker.starProjection) atTop (𝓝 P)) : P v = v

end Lax428416.NormalIncidence
end

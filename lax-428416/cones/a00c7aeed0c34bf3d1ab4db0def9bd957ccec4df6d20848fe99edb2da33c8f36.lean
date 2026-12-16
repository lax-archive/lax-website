-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Comp
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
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

-- Lax428416.AnalyticStratification
section
namespace Lax428416.AnalyticStratification

open Filter

open scoped Topology

open Trajectory Set

/-- A chart of a resolution above a central point. The spatial and parameter maps
are the two coordinates of the proper map, expressed in the chart. The final
two conditions describe their differentials on the upper and central strata. -/
structure RamifiedChart {X : Type*} [TopologicalSpace X] {n : ℕ}
    (r : X → Point ℂ n × ℂ) (S : Set (Point ℂ n × ℂ)) (x : X)
    (K : Submodule ℝ (Point ℂ n)) (V : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)) where
  dim : ℕ
  chart : OpenPartialHomeomorph X (ℂ × Point ℂ dim)
  source : x ∈ chart.source
  b : Point ℂ dim
  center : chart x = (0, b)
  m : ℕ
  g : ℂ × Point ℂ dim → ℂ
  q : Point ℂ dim → ℂ
  smooth_spatial : ContDiffAt ℂ 1 (fun z => (r (chart.symm z)).1) (0, b)
  smooth_unit : ContDiffAt ℂ 1 g (0, b)
  nonzero_unit : g (0, b) ≠ 0
  smooth_factor : ContDiffAt ℂ 1 q b
  parameter : (fun z => (r (chart.symm z)).2) =ᶠ[𝓝 (0, b)]
    fun z => z.1 ^ (m+1) * g z * q z.2
  upper_tangent : ∀ᶠ u in 𝓝[r ⁻¹' S] x, ∀ h : ℂ × Point ℂ dim,
    fderiv ℂ (fun z => (r (chart.symm z)).2) (chart u) h = 0 →
    fderiv ℂ (fun z => (r (chart.symm z)).1) (chart u) h ∈ V (r u)
  central_rank : ∀ v ∈ K, ∃ w : Point ℂ dim,
    fderiv ℂ (fun z => (r (chart.symm z)).1) (0, b) (0, w) = v ∧
    ∀ᶠ y in 𝓝 b, fderiv ℂ q y w = 0

axiom thom_of_normal_crossings_resolution {X : Type*} [TopologicalSpace X]
    [FirstCountableTopology X] {n : ℕ} (r : X → Point ℂ n × ℂ) (proper : IsProperMap r)
    (S : Set (Point ℂ n × ℂ)) (cover : S ⊆ range r) (a : Point ℂ n × ℂ)
    (K : Submodule ℝ (Point ℂ n)) (V : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n))
    (charts : ∀ x, r x = a → Nonempty (RamifiedChart r S x K V))
    (z : ℕ → Point ℂ n × ℂ) (hz : ∀ i, z i ∈ S) (lim : Tendsto z atTop (𝓝 a))
    (P : Point ℂ n →L[ℝ] Point ℂ n)
    (planes : Tendsto (fun i => (V (z i)).starProjection) atTop (𝓝 P)) :
    ∀ v ∈ K, P v = v

end Lax428416.AnalyticStratification
end

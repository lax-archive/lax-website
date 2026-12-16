-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Comp
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Dynamics.Flow
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Mathlib.Geometry.Manifold.VectorBundle.Tangent
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Instances.Sign
import Mathlib.Topology.Maps.Proper.Basic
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
end Lax428416.MilnorTube
end

-- Lax428416.AnalyticCurveSelection
section
namespace Lax428416.AnalyticCurveSelection
end Lax428416.AnalyticCurveSelection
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

end Lax428416.AnalyticStratification
end

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows

open Set Metric

open scoped ContDiff Topology

/-- Local one-parameter group with the continuation law for composable times. -/
structure LocalFlow (X : Type*) [TopologicalSpace X] where
  domain : Set (ℝ × X)
  act : ℝ → X → X
  isOpen_domain : IsOpen domain
  continuousOn_act : ContinuousOn (Function.uncurry act) domain
  zero_mem : ∀ x, (0, x) ∈ domain
  act_zero : ∀ x, act 0 x = x
  compose : ∀ {s t : ℝ} {x : X}, (s, x) ∈ domain → (t, act s x) ∈ domain →
    (t + s, x) ∈ domain ∧ act (t + s) x = act t (act s x)

end Lax428416.CoordinateFlows
end

-- Lax428416.ControlledLifts
section
namespace Lax428416.ControlledLifts

open Set Filter Bundle Lax428416.CoordinateFlows

open scoped Topology Manifold ContDiff

/-- A proper control tube around a frontier point. Its lower flow transports
the retraction coordinate and keeps the radius fixed. -/
structure ContinuationTube {X : Type} [TopologicalSpace X] (S : Set X)
    (L : LocalFlow S) (q : X) where
  Y : Type
  [topology : TopologicalSpace Y]
  [hausdorff : T2Space Y]
  U : Set X
  neighborhood : U ∈ 𝓝 q
  c : U → Y
  proper : IsProperMap c
  lower : Flow ℝ Y
  radius : Y → ℝ
  invariant : ∀ t y, radius (lower t y) = radius y
  positive : ∀ u : U, u.val ∈ S → 0 < radius (c u)
  zero : ∀ u : U, u.val = q → radius (c u) = 0
  follows : ∀ y : S, ∀ u : U, u.val = y.val → ∀ᶠ h in 𝓝 (0 : ℝ),
    ∃ z : U, z.val = (L.act h y).val ∧ c z = lower h (c u)

attribute [instance] ContinuationTube.topology ContinuationTube.hausdorff

/-- Local control data along the reference stratum. A retraction together
with its radius separates the points of radius zero. -/
structure GluingTube {X : Type} [TopologicalSpace X] (act : ℝ → X → X) (x : X) where
  Y : Type
  [topology : TopologicalSpace Y]
  [hausdorff : T2Space Y]
  U : Set X
  neighborhood : U ∈ 𝓝 x
  c : U → Y
  proper : IsProperMap c
  lower : Flow ℝ Y
  follows : ∀ u : U, ∀ᶠ h in 𝓝 (0 : ℝ),
    ∃ z : U, z.val = act h u.val ∧ c z = lower h (c u)
  separates : ∀ t (u : U), c u = lower t (c ⟨x, mem_of_mem_nhds neighborhood⟩) → u.val = act t x

attribute [instance] GluingTube.topology GluingTube.hausdorff

end Lax428416.ControlledLifts
end

-- Lax428416.MilnorStratification
section
namespace Lax428416.MilnorStratification
end Lax428416.MilnorStratification
end

-- Lax428416.ResolvedMilnorTube
section
namespace Lax428416.ResolvedMilnorTube

open AnalyticCurveSelection AnalyticStratification ControlledLifts CoordinateFlows

open MilnorStratification MilnorTube MilnorFiber Trajectory Set Metric Filter

open scoped Topology

/-- A proper parametrization with normal-crossings charts above a central point. -/
structure ParameterResolution {n : ℕ} (S : Set (Point ℂ n × ℂ)) (a : Point ℂ n × ℂ)
    (K : Submodule ℝ (Point ℂ n)) (V : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)) where
  X : Type
  [topology : TopologicalSpace X]
  [firstCountable : FirstCountableTopology X]
  projection : X → Point ℂ n × ℂ
  proper : IsProperMap projection
  cover : S ⊆ range projection
  charts : ∀ x, projection x = a → Nonempty (RamifiedChart projection S x K V)

attribute [instance] ParameterResolution.topology ParameterResolution.firstCountable

end Lax428416.ResolvedMilnorTube
end

-- Lax428416.RadialCritical
section
namespace Lax428416.RadialCritical

open MilnorTube MilnorFiber ResolvedMilnorTube Trajectory Set Metric Filter

open scoped Topology

axiom proper_radial_gap {X : Type*} [TopologicalSpace X] {n : ℕ}
    (p : X → Point ℂ n × ℂ) (proper : IsProperMap p) (D : Set X) (C : Set (Point ℂ n × ℂ))
    (cover : C ⊆ p '' D)
    (localGap : ∀ a, p a = 0 → ∀ᶠ y in 𝓝 a, y ∈ closure D → (p y).2 = 0 → (p y).1 = 0) :
    ∀ᶠ x in 𝓝 (0 : Point ℂ n), (x, (0 : ℂ)) ∈ closure C → x = 0

end Lax428416.RadialCritical
end

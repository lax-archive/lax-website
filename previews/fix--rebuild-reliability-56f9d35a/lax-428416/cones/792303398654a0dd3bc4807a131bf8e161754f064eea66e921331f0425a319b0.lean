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

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

def nearby (p : ℝ → ℂ → Prop) : Prop :=
  ∀ᶠ δ : ℝ in 𝓝[>] 0, ∀ᶠ ε : ℂ in 𝓝[≠] 0, p δ ε

def fiber (F : Family n k) (δ : ℝ) (ε : ℂ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ F (x, ε) = 0}

end Lax428416.MilnorFiber
end

-- Lax428416.MilnorTube
section
namespace Lax428416.MilnorTube

open Trajectory MilnorFiber Set Metric Filter

open scoped Topology

abbrev Base := ℝ × ℂ

abbrev ClosedTotal {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) :=
  {z : U × closedBall (0 : Point ℂ n) b //
    ‖(z.2 : Point ℂ n)‖ ≤ z.1.val.1 ∧ F (z.2, z.1.val.2) = 0}

def puncturedDisk (η : ℝ) : Set ℂ := ball 0 η \ {0}

end Lax428416.MilnorTube
end

-- Lax428416.AnalyticCurveSelection
section
namespace Lax428416.AnalyticCurveSelection

open Set Filter

open scoped Topology

variable {E F : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- The test functions for the sign locus are locally zero or products of
powers of regular analytic parameters and a nonvanishing continuous function. -/
def HasNormalCrossingSignsAt (D : Set E) (a : E) : Prop :=
  ∃ (m k : ℕ) (p : E → Fin m → ℝ) (f : Fin k → E → ℝ) (P : (Fin k → SignType) → Prop),
    AnalyticAt ℝ p a ∧ Function.Surjective (fderiv ℝ p a) ∧
    (∀ j, (∀ᶠ y in 𝓝 a, f j y = 0) ∨ ∃ (d : Fin m → ℕ) (u : E → ℝ),
      ContinuousAt u a ∧ u a ≠ 0 ∧ ∀ᶠ y in 𝓝 a, f j y = u y * ∏ i, p y i ^ d i) ∧
    ∀ᶠ y in 𝓝 a, y ∈ D ↔ P (fun j => SignType.sign (f j y))

/-- A finite family of parametrizations covers the locus near the base point.
On each compact representative above that point, the pulled-back locus is
specified by normal-crossing sign tests. -/
def HasCompactSignResolutionAt (s : Set F) (x : F) : Prop :=
  ∃ (d m : ℕ) (π : Fin m → (Fin d → ℝ) → F) (K D : Fin m → Set (Fin d → ℝ)),
    (∀ i, IsCompact (K i)) ∧ (∀ i, ContinuousOn (π i) (K i)) ∧
    (∀ᶠ y in 𝓝 x, y ∈ s → ∃ i, y ∈ π i '' (K i ∩ D i)) ∧
    (∀ i, MapsTo (π i) (D i) s) ∧
    ∀ i a, a ∈ K i ∩ closure (D i) → π i a = x →
      AnalyticAt ℝ (π i) a ∧ HasNormalCrossingSignsAt (D i) a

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

abbrev Coordinates (m : ℕ) := Fin m → ℝ

def LiftsTranslation {X : Type*} [TopologicalSpace X] {m : ℕ}
    (L : LocalFlow X) (p : X → Coordinates m) (v : Coordinates m) : Prop :=
  ∀ t x, (t,x) ∈ L.domain → p (L.act t x) = p x + t • v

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

/-- Evaluate the flow belonging to the stratum of the initial point. -/
def stratumAct {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (G : ∀ i, Flow ℝ {x : X // label x = i}) (t : ℝ) (x : X) : X :=
  (G (label x) t ⟨x, rfl⟩).val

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

/-- Evaluate an individual stratum's local action at the initial point. -/
def localStratumAct {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (L : ∀ i, LocalFlow {x : X // label x = i}) (t : ℝ) (x : X) : X :=
  ((L (label x)).act t ⟨x, rfl⟩).val

/-- A control tube about a point in a fixed stratum. Its retraction and
radius commute locally with the given stratumwise integral curves. -/
structure RetractionTube {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (L : ∀ i, LocalFlow {x : X // label x = i}) (q : X) where
  U : Set X
  neighborhood : U ∈ 𝓝 q
  retract : U → {x : X // label x = label q}
  radius : U → ℝ
  proper : IsProperMap (fun u => (retract u, radius u))
  fixes : ∀ u : U, label u.val = label q → (retract u).val = u.val
  nonneg : ∀ u, 0 ≤ radius u
  zero_iff : ∀ u : U, radius u = 0 ↔ label u.val = label q
  follows : ∀ u : U, ∀ᶠ h in 𝓝 (0 : ℝ), ∃ z : U,
    z.val = localStratumAct label L h u.val ∧
    retract z = (L (label q)).act h (retract u) ∧ radius z = radius u

end Lax428416.ControlledLifts
end

-- Lax428416.MilnorStratification
section
namespace Lax428416.MilnorStratification

open Trajectory MilnorFiber MilnorTube CoordinateFlows Set Metric Filter

open scoped Topology

def Boundary {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) : Set (ClosedTotal F U b) :=
  {z | ‖(z.val.2 : Point ℂ n)‖ = z.val.1.val.1}

def CentralPoints {n : ℕ} (S : Set (Point ℂ n × ℂ)) : Set (Point ℂ n) :=
  {x | x ≠ 0 ∧ (x, (0 : ℂ)) ∈ closure S}

end Lax428416.MilnorStratification
end

-- Lax428416.ResolvedMilnorTube
section
namespace Lax428416.ResolvedMilnorTube

open AnalyticCurveSelection AnalyticStratification ControlledLifts CoordinateFlows

open MilnorStratification MilnorTube MilnorFiber Trajectory Set Metric Filter

open scoped Topology

/-- The part of a labeled locus with a specified label. -/
def piece {X : Type*} {ι : Type*} {S : Set X} (label : S → ι) (j : ι) : Set X :=
  {x | ∃ h : x ∈ S, label ⟨x,h⟩ = j}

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

/-- Analytic data on finitely many central and noncentral strata. -/
structure ResolvedTangents (n : ℕ) where
  locus : Set (Point ℂ n × ℂ)
  central : Point ℂ n → Submodule ℝ (Point ℂ n)
  vertical : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)
  centralCount : ℕ
  verticalCount : ℕ
  centralLabel : CentralPoints locus → Fin centralCount
  verticalLabel : locus → Fin verticalCount
  radius : ℝ
  radius_pos : 0 < radius
  tangents : ∀ j, ∀ x ∈ piece centralLabel j,
    tangentConeAt ℝ (piece centralLabel j) x ⊆ (central x : Set (Point ℂ n))
  signs : ∀ j, ∀ ε : ℝ, 0 < ε → HasCompactSignResolutionAt
    {x ∈ piece centralLabel j | ε ≤ infDist (NormedSpace.normalize x) (central x : Set (Point ℂ n))} 0
  parameter : ∀ x ∈ CentralPoints locus, ‖x‖ < radius → ∀ j,
    Nonempty (ParameterResolution (piece verticalLabel j) (x,0) (central x) vertical)

/-- Coordinate lifts on each stratum with proper control tubes at its frontier.
The sphere boundary is a union of strata for each coordinate lift. -/
def ControlledAt {n k : ℕ} (F : Family n k) (b : ℝ) (q : Base) : Prop :=
  ∃ U : Set Base, IsOpen U ∧ q ∈ U ∧ U ⊆ Ioo 0 b ×ˢ ball 0 b ∧
    ∃ (c : U ≃ₜ Coordinates 3) (m : ℕ) (label : ClosedTotal F U b → Fin m),
      (∀ j, ∀ q ∈ closure {z | label z = j}, label q ≤ j) ∧
      (∃ boundary : Set (Fin m), ∀ z, z ∈ Boundary F U b ↔ label z ∈ boundary) ∧
      ∀ i : Fin 3, ∃ L : ∀ j, LocalFlow {z // label z = j},
        (∀ j, LiftsTranslation (L j) (fun z => c z.val.val.1) (Pi.single i 1)) ∧
        ∀ q, Nonempty (RetractionTube label L q)

axiom stability_of_resolutions {n k : ℕ} (F : Family n k) (hF : AnalyticAt ℂ F 0)
    (data : ∀ b : ℝ, 0 < b → ∃ d : ResolvedTangents n,
      ∀ r ∈ Ioo 0 d.radius, ∀ e ∈ puncturedDisk d.radius,
        (∀ x : Point ℂ n, (x,e) ∈ d.locus → ‖x‖ = r →
          ∃ w ∈ d.vertical (x,e), inner ℝ x w ≠ 0) → ControlledAt F b (r,e)) :
    ∃ (δ₀ : ℝ) (ε₀ : ℂ), 0 < δ₀ ∧ ε₀ ≠ 0 ∧ nearby fun δ ε =>
      Nonempty (ContinuousMap.HomotopyEquiv (fiber F δ ε) (fiber F δ₀ ε₀))

end Lax428416.ResolvedMilnorTube
end

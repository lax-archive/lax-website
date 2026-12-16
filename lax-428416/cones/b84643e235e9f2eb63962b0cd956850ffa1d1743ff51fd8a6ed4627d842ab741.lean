-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Dynamics.Flow
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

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

-- Lax428416.MilnorStratification
section
namespace Lax428416.MilnorStratification

open Trajectory MilnorFiber MilnorTube CoordinateFlows Set Metric Filter

open scoped Topology

def Boundary {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) : Set (ClosedTotal F U b) :=
  {z | ‖(z.val.2 : Point ℂ n)‖ = z.val.1.val.1}

/-- Lifts of the three coordinate directions in real coordinates on an open part of the base. -/
def HasLocalLifts {n k : ℕ} (F : Family n k) (b : ℝ) (q : Base) : Prop :=
  ∃ U : Set Base, IsOpen U ∧ q ∈ U ∧ U ⊆ Ioo 0 b ×ˢ ball 0 b ∧
    ∃ (c : U ≃ₜ Coordinates 3) (L : Fin 3 → LocalFlow (ClosedTotal F U b)),
      (∀ i, LiftsTranslation (L i) (fun z => c z.val.1) (Pi.single i 1)) ∧
      ∀ i t x, (t,x) ∈ (L i).domain → x ∈ Boundary F U b → (L i).act t x ∈ Boundary F U b

def CentralPoints {n : ℕ} (S : Set (Point ℂ n × ℂ)) : Set (Point ℂ n) :=
  {x | x ≠ 0 ∧ (x, (0 : ℂ)) ∈ closure S}

/-- The two tangent-plane limit conditions and controlled local lifts on transverse spheres. -/
structure StratifiedLifts {n k : ℕ} (F : Family n k) (b : ℝ) where
  locus : Set (Point ℂ n × ℂ)
  central : Point ℂ n → Submodule ℝ (Point ℂ n)
  vertical : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)
  centralCount : ℕ
  verticalCount : ℕ
  centralStratum : CentralPoints locus → Fin centralCount
  verticalStratum : locus → Fin verticalCount
  radius : ℝ
  radius_pos : 0 < radius
  whitney : ∀ (x : ℕ → Point ℂ n) (hx : ∀ i, x i ∈ CentralPoints locus),
    (∀ i, centralStratum ⟨x i, hx i⟩ = centralStratum ⟨x 0, hx 0⟩) → Tendsto x atTop (𝓝 0) →
    ∀ (v : Point ℂ n) (P : Point ℂ n →L[ℝ] Point ℂ n),
      Tendsto (fun i => ‖x i‖⁻¹ • x i) atTop (𝓝 v) →
      Tendsto (fun i => (central (x i)).starProjection) atTop (𝓝 P) → P v = v
  thom : ∀ x ∈ CentralPoints locus, ‖x‖ < radius →
    ∀ (y : ℕ → Point ℂ n × ℂ) (hy : ∀ i, y i ∈ locus),
    (∀ i, verticalStratum ⟨y i, hy i⟩ = verticalStratum ⟨y 0, hy 0⟩) → Tendsto y atTop (𝓝 (x,0)) →
    ∀ P : Point ℂ n →L[ℝ] Point ℂ n, Tendsto (fun i => (vertical (y i)).starProjection) atTop (𝓝 P) →
      ∀ v ∈ central x, P v = v
  lifts : ∀ r ∈ Ioo 0 radius, ∀ e ∈ puncturedDisk radius,
    (∀ x : Point ℂ n, (x,e) ∈ locus → ‖x‖ = r → ∃ w ∈ vertical (x,e), inner ℝ x w ≠ 0) →
    HasLocalLifts F b (r,e)

axiom stability_on_proper_representative {n k : ℕ} (F : Family n k) (b : ℝ)
    (proper : ∀ U : Set Base, U ⊆ Ioo 0 b ×ˢ ball 0 b →
      IsProperMap (fun z : ClosedTotal F U b => z.val.1)) (d : StratifiedLifts F b) :
    ∃ (δ₀ : ℝ) (ε₀ : ℂ), 0 < δ₀ ∧ ε₀ ≠ 0 ∧ nearby fun δ ε =>
      Nonempty (ContinuousMap.HomotopyEquiv (fiber F δ ε) (fiber F δ₀ ε₀))

end Lax428416.MilnorStratification
end

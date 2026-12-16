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

def HasClosedChart {n k : ℕ} (F : Family n k) (p : Base) : Prop :=
  ∃ (U : Set Base) (b : ℝ), IsOpen U ∧ p ∈ U ∧ (∀ q ∈ U, q.1 ≤ b) ∧
    ∃ (M : Type) (_ : TopologicalSpace M) (boundary : Set M)
      (e : ClosedTotal F U b ≃ₜ U × M), ∀ z,
        (e z).1 = z.val.1 ∧ (‖(z.val.2 : Point ℂ n)‖ = z.val.1.val.1 ↔ (e z).2 ∈ boundary)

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

axiom closed_chart_of_lifts {n k : ℕ} (F : Family n k) (b : ℝ) (q : Base)
    (proper : ∀ U : Set Base, U ⊆ Ioo 0 b ×ˢ ball 0 b →
      IsProperMap (fun z : ClosedTotal F U b => z.val.1)) (h : HasLocalLifts F b q) :
    HasClosedChart F q

end Lax428416.MilnorStratification
end

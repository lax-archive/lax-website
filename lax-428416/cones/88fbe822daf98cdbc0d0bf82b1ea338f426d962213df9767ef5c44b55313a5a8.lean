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

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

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

def Total {n k : ℕ} (F : Family n k) (U : Set Base) :=
  {z : U × Point ℂ n // z.2 ∈ fiber F z.1.val.1 z.1.val.2}

instance {n k : ℕ} {F : Family n k} {U : Set Base} : TopologicalSpace (Total F U) :=
  inferInstanceAs (TopologicalSpace (Subtype _))

def projection {n k : ℕ} (F : Family n k) (U : Set Base) (z : Total F U) : U := z.val.1

def HasChart {n k : ℕ} (F : Family n k) (p : Base) : Prop :=
  ∃ U : Set Base, IsOpen U ∧ p ∈ U ∧ ∃ (M : Type) (_ : TopologicalSpace M),
    IsHomeomorphicTrivialFiberBundle M (projection F U)

abbrev ClosedTotal {n k : ℕ} (F : Family n k) (U : Set Base) (b : ℝ) :=
  {z : U × closedBall (0 : Point ℂ n) b //
    ‖(z.2 : Point ℂ n)‖ ≤ z.1.val.1 ∧ F (z.2, z.1.val.2) = 0}

def HasClosedChart {n k : ℕ} (F : Family n k) (p : Base) : Prop :=
  ∃ (U : Set Base) (b : ℝ), IsOpen U ∧ p ∈ U ∧ (∀ q ∈ U, q.1 ≤ b) ∧
    ∃ (M : Type) (_ : TopologicalSpace M) (boundary : Set M)
      (e : ClosedTotal F U b ≃ₜ U × M), ∀ z,
        (e z).1 = z.val.1 ∧ (‖(z.val.2 : Point ℂ n)‖ = z.val.1.val.1 ↔ (e z).2 ∈ boundary)

def puncturedDisk (η : ℝ) : Set ℂ := ball 0 η \ {0}

def HasTubeCharts {n k : ℕ} (F : Family n k) : Prop :=
  ∃ R : ℝ, 0 < R ∧ ∀ r ∈ Ioo 0 R, ∃ l u η : ℝ,
    r ∈ Ioo l u ∧ 0 < η ∧ ∀ p ∈ Ioo l u ×ˢ puncturedDisk η, HasChart F p

axiom charts_of_transversality {n k : ℕ} (F : Family n k) (S : Set (Point ℂ n × ℂ))
    (T : Point ℂ n → Submodule ℝ (Point ℂ n))
    (V : Point ℂ n × ℂ → Submodule ℝ (Point ℂ n)) (R : ℝ) (hR : 0 < R)
    (whitney : Tendsto (fun x => Metric.infDist (‖x‖⁻¹ • x) (T x : Set (Point ℂ n)))
      (𝓝[{x : Point ℂ n | x ≠ 0 ∧ (x, (0 : ℂ)) ∈ closure S}] 0) (𝓝 0))
    (thom : ∀ x : Point ℂ n, x ≠ 0 → ‖x‖ < R → (x, (0 : ℂ)) ∈ closure S →
      ∀ v ∈ T x, ∀ W ∈ 𝓝 v, ∀ᶠ p in 𝓝[S] (x, (0 : ℂ)), ∃ w ∈ V p, w ∈ W)
    (isotopy : ∀ r ∈ Ioo 0 R, ∀ e ∈ puncturedDisk R,
      (∀ x : Point ℂ n, (x,e) ∈ S → ‖x‖ = r → ∃ w ∈ V (x,e), inner ℝ x w ≠ 0) →
      HasClosedChart F (r,e)) : HasTubeCharts F

end Lax428416.MilnorTube
end

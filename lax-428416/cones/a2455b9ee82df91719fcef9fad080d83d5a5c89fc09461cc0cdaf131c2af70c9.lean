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

def Total {n k : ℕ} (F : Family n k) (U : Set Base) :=
  {z : U × Point ℂ n // z.2 ∈ fiber F z.1.val.1 z.1.val.2}

instance {n k : ℕ} {F : Family n k} {U : Set Base} : TopologicalSpace (Total F U) :=
  inferInstanceAs (TopologicalSpace (Subtype _))

def projection {n k : ℕ} (F : Family n k) (U : Set Base) (z : Total F U) : U := z.val.1

def HasChart {n k : ℕ} (F : Family n k) (p : Base) : Prop :=
  ∃ U : Set Base, IsOpen U ∧ p ∈ U ∧ ∃ (M : Type) (_ : TopologicalSpace M),
    IsHomeomorphicTrivialFiberBundle M (projection F U)

def puncturedDisk (η : ℝ) : Set ℂ := ball 0 η \ {0}

def HasTubeCharts {n k : ℕ} (F : Family n k) : Prop :=
  ∃ R : ℝ, 0 < R ∧ ∀ r ∈ Ioo 0 R, ∃ l u η : ℝ,
    r ∈ Ioo l u ∧ 0 < η ∧ ∀ p ∈ Ioo l u ×ˢ puncturedDisk η, HasChart F p

axiom stable_of_charts {n k : ℕ} (F : Family n k) (charts : HasTubeCharts F) :
    ∃ (δ₀ : ℝ) (ε₀ : ℂ), 0 < δ₀ ∧ ε₀ ≠ 0 ∧ nearby fun δ ε =>
      Nonempty (fiber F δ ε ≃ₜ fiber F δ₀ ε₀)

end Lax428416.MilnorTube
end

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

def puncturedDisk (η : ℝ) : Set ℂ := ball 0 η \ {0}

end Lax428416.MilnorTube
end

-- Lax428416.FiniteMilnorFiber
section
namespace Lax428416.FiniteMilnorFiber

open Set Filter Trajectory MilnorFiber MilnorTube

open scoped Topology

def LocallyBounded {n k : ℕ} (F : Family n k) : Prop :=
  ∃ (R : ℝ) (N : ℕ), 0 < R ∧ ∀ e ∈ puncturedDisk R, ∀ s : Finset (Point ℂ n),
    (∀ x ∈ s, x ∈ fiber F R e) → s.card ≤ N

def Accumulates {n k : ℕ} (F : Family n k) (m : ℕ) : Prop :=
  (0 : (Fin m → Point ℂ n) × ℂ) ∈ closure {z |
    (∀ i, F (z.1 i,z.2) = 0) ∧ Function.Injective z.1 ∧ z.2 ≠ 0}

axiom stable_of_bounded_configurations {n k : ℕ} (F : Family n k) (bounded : LocallyBounded F)
    (persist : ∀ m, Accumulates F m → ∀ r : ℝ, 0 < r → ∀ᶠ e : ℂ in 𝓝[≠] 0,
      ∃ u : Fin m → Point ℂ n, Function.Injective u ∧ ∀ i, u i ∈ fiber F r e) :
    ∃ (d : ℕ), nearby fun r e => Nonempty (fiber F r e ≃ₜ Fin d)

end Lax428416.FiniteMilnorFiber
end

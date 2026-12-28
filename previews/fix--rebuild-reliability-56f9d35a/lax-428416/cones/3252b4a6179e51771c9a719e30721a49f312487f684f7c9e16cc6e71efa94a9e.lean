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

end Lax428416.MilnorFiber
end

-- Lax428416.PuncturedRegularFiber
section
namespace Lax428416.PuncturedRegularFiber

open Set Filter Lax428416.Trajectory Lax428416.MilnorFiber

open scoped Topology

def HasTransverseBands {n k : ℕ} (F : Family n k) : Prop :=
  ∃ R : ℝ, 0 < R ∧ ∀ r ∈ Ioo 0 R, ∃ l u η : ℝ, r ∈ Ioo l u ∧ 0 < η ∧
    ∀ (x : Point ℂ n) (e : ℂ), ‖x‖ ∈ Ioo l u → ‖e‖ < η → e ≠ 0 → F (x,e) = 0 →
      ∃ w ∈ tangentConeAt ℝ ({y | F y = 0} ∩ {y | y.2 = e}) (x,e), inner ℝ x w.1 ≠ 0

end Lax428416.PuncturedRegularFiber
end

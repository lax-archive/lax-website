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
import Mathlib.MeasureTheory.Measure.Lebesgue.Complex
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

noncomputable def lieJet (ξ : Point 𝕜 n → Point 𝕜 n)
    (P : Point 𝕜 n → 𝕜) : ℕ → Point 𝕜 n → 𝕜
  | 0 => P
  | j + 1 => fun x => fderiv 𝕜 (lieJet ξ P j) x (ξ x)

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

def regular (F : Family n k) (δ : ℝ) (ε : ℂ) : Prop :=
  ∀ x ∈ fiber F δ ε, Function.Surjective (fderiv ℂ (fun y => F (y, ε)) x)

noncomputable def jets (ξ : Point ℂ n → Point ℂ n) (F : Point ℂ n × ℂ → ℂ)
    (k : ℕ) : Family n k :=
  fun (x, ε) j => lieJet ξ (fun y => F (y, ε)) j.val x

end Lax428416.MilnorFiber
end

-- Lax428416.GenericDeformation
section
namespace Lax428416.GenericDeformation

open Trajectory MilnorFiber MeasureTheory Filter

open scoped Topology BigOperators

variable {n : ℕ}

noncomputable def perturb (P l : Point ℂ n → ℂ) (c : Fin n → ℂ)
    (u : Point ℂ n × ℂ) : ℂ :=
  P u.1 + u.2 * ∑ j, c j * l u.1 ^ j.val

axiom genericRegular (P l : Point ℂ n → ℂ) (ξ : Point ℂ n → Point ℂ n)
    (hP : AnalyticAt ℂ P 0) (hl : AnalyticAt ℂ l 0) (hξ : AnalyticAt ℂ ξ 0)
    (ht : lieJet ξ l 1 0 ≠ 0) :
    (∀ᶠ δ : ℝ in 𝓝[>] 0, ∀ᵐ c : Fin n → ℂ, ∀ j < n,
      regular (jets ξ (perturb P l c) (j + 1)) δ 1) ∧
    (∀ᵐ c : Fin n → ℂ, ∀ j < n, nearby (regular (jets ξ (perturb P l c) (j + 1))))

end Lax428416.GenericDeformation
end

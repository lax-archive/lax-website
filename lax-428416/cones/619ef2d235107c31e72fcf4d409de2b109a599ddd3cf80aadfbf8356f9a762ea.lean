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
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def IsTrajectory (ξ : Point 𝕜 n → Point 𝕜 n) (γ : 𝕜 → Point 𝕜 n) : Prop :=
  γ 0 = 0 ∧ AnalyticAt 𝕜 γ 0 ∧ ∀ᶠ t in 𝓝 0, HasDerivAt γ (ξ (γ t)) t

noncomputable def order (P : Point 𝕜 n → 𝕜) (γ : 𝕜 → Point 𝕜 n) : ℕ∞ :=
  analyticOrderAt (fun t => P (γ t)) 0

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

noncomputable def euler (X : Type) [TopologicalSpace X] : ℤ :=
  (((AlgebraicTopology.singularChainComplexFunctor (ModuleCat.{0} ℚ)).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X)).homologyEulerChar

def regular (F : Family n k) (δ : ℝ) (ε : ℂ) : Prop :=
  ∀ x ∈ fiber F δ ε, Function.Surjective (fderiv ℂ (fun y => F (y, ε)) x)

noncomputable def jets (ξ : Point ℂ n → Point ℂ n) (F : Point ℂ n × ℂ → ℂ)
    (k : ℕ) : Family n k :=
  fun (x, ε) j => lieJet ξ (fun y => F (y, ε)) j.val x

end Lax428416.MilnorFiber
end

-- Lax428416.EulerMultiplicity
section
namespace Lax428416.EulerMultiplicity

open Trajectory MilnorFiber

open scoped BigOperators

variable {n μ : ℕ} (ξ : Point ℂ n → Point ℂ n) (γ : ℂ → Point ℂ n)
  (F : Point ℂ n × ℂ → ℂ)

noncomputable def eulerSum (r : ℕ) (δ : ℝ) (ε : ℂ) : ℤ :=
  ∑ j ∈ Finset.range r, euler (fiber (jets ξ F (j + 1)) δ ε)

axiom smoothDeformation (hξ : AnalyticAt ℂ ξ 0) (hreg : ξ 0 ≠ 0)
    (hγ : IsTrajectory ξ γ) (hF : AnalyticAt ℂ F 0)
    (hμ : order (fun x => F (x, 0)) γ = μ)
    (hs : ∀ j < n, nearby (regular (jets ξ F (j + 1)))) :
    nearby fun δ ε => (μ : ℤ) = eulerSum ξ F n δ ε

end Lax428416.EulerMultiplicity
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.Algebra.MvPolynomial.Degrees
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

end Lax428416.MilnorFiber
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData

open Trajectory

open scoped BigOperators

abbrev Poly (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := MvPolynomial (Fin n) 𝕜

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

noncomputable def value (P : Poly 𝕜 n) (x : Point 𝕜 n) : 𝕜 :=
  MvPolynomial.eval (fun i => x i) P

end Lax428416.PolynomialData
end

-- Lax428416.LocalBettiBound
section
namespace Lax428416.LocalBettiBound

open Trajectory MilnorFiber PolynomialData

noncomputable def betti (X : Type) [TopologicalSpace X] (j : ℕ) : ℕ :=
  Module.finrank ℚ (((AlgebraicTopology.singularHomologyFunctor (ModuleCat.{0} ℚ) j).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X))

axiom milnorBound {n k D : ℕ} (G : Family n k) (hG : AnalyticAt ℂ G 0)
    (hk : 0 < k) (hkn : k ≤ n) (hD : 1 ≤ D) (hs : nearby (regular G))
    (hdeg : ∀ ε i, ∃ A : Poly ℂ n, A.totalDegree ≤ D ∧ (fun x => G (x, ε) i) = value A) :
    nearby fun δ ε => ∃ I : Finset ℕ,
      (∀ j ∉ I, betti (fiber G δ ε) j = 0) ∧
      ∑ j ∈ I, betti (fiber G δ ε) j ≤ D * (2 * D - 1) ^ (2 * n - 1)

end Lax428416.LocalBettiBound
end

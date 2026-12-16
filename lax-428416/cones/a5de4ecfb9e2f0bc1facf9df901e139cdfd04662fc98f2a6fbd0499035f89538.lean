-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def IsTrajectory (ξ : Point 𝕜 n → Point 𝕜 n) (γ : 𝕜 → Point 𝕜 n) : Prop :=
  γ 0 = 0 ∧ AnalyticAt 𝕜 γ 0 ∧ ∀ᶠ t in 𝓝 0, HasDerivAt γ (ξ (γ t)) t

end Lax428416.Trajectory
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

noncomputable def field (Q : Fin n → Poly 𝕜 n) (x : Point 𝕜 n) : Point 𝕜 n :=
  WithLp.toLp 2 (fun i => value (Q i) x)

def bound (n p q : ℕ) : ℕ :=
  2 ^ (2 * n - 1) * ∑ j ∈ Finset.range n, (p + j * (q - 1)) ^ (2 * n)

end Lax428416.PolynomialData
end

-- Lax428416.IsolatedZeros
section
namespace Lax428416.IsolatedZeros

open Trajectory PolynomialData Filter

open scoped Topology BigOperators

def cluster (g : ℕ → ℂ → ℂ) (M : ℕ) : Prop :=
  ∀ r : ℝ, 0 < r → ∃ᶠ ν in atTop, ∃ s : Finset ℂ,
    (∀ z ∈ s, ‖z‖ < r ∧ g ν z = 0 ∧ analyticOrderAt (g ν) z ≠ ⊤) ∧
    M ≤ ∑ z ∈ s, (analyticOrderAt (g ν) z).toNat

axiom cluster_le {n p q M : ℕ} (P : Poly ℂ n) (Q : Fin n → Poly ℂ n)
    (γ : ℂ → Point ℂ n) (S : ℕ → Poly ℂ n)
    (hp : n - 1 ≤ p) (hP : P.totalDegree ≤ p) (hq : 1 ≤ q)
    (hQ : ∀ i, (Q i).totalDegree ≤ q) (hreg : field Q 0 ≠ 0)
    (hγ : IsTrajectory (field Q) γ)
    (hzero : ∀ᶠ t in 𝓝 0, value P (γ t) = 0)
    (hS : ∀ ν, (S ν).totalDegree ≤ p)
    (hlim : ∀ a, Tendsto (fun ν => (S ν).coeff a) atTop (𝓝 (P.coeff a)))
    (hM : cluster (fun ν t => value (S ν) (γ t)) M) :
    M ≤ bound n p q

end Lax428416.IsolatedZeros
end

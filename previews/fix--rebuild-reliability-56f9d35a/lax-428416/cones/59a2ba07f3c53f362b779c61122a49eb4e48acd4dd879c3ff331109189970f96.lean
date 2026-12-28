-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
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

noncomputable def order (P : Point 𝕜 n → 𝕜) (γ : 𝕜 → Point 𝕜 n) : ℕ∞ :=
  analyticOrderAt (fun t => P (γ t)) 0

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

-- Lax428416.PolynomialJets
section
namespace Lax428416.PolynomialJets

open Trajectory PolynomialData

open scoped BigOperators

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

noncomputable def derivative (Q : Fin n → Poly 𝕜 n) (P : Poly 𝕜 n) : Poly 𝕜 n :=
  ∑ j, Q j * MvPolynomial.pderiv j P

end Lax428416.PolynomialJets
end

-- Lax428416.FiniteJets
section
namespace Lax428416.FiniteJets

open Trajectory PolynomialData PolynomialJets

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

/-- The first nonzero Lie derivative at the origin through order `B`,
or infinity if all `B + 1` tests vanish. This depends only on polynomial data. -/
noncomputable def jetOrder (P : Poly 𝕜 n) (Q : Fin n → Poly 𝕜 n) (B : ℕ) : ℕ∞ := by
  classical
  exact ((Finset.range (B + 1)).filter fun j =>
    value ((derivative Q)^[j] P) 0 ≠ 0).inf fun j => (j : ℕ∞)

axiom order_eq_jetOrder {p q : ℕ} (P : Poly ℂ n) (Q : Fin n → Poly ℂ n)
    (γ : ℂ → Point ℂ n) (hP : P.totalDegree ≤ p) (hq : 1 ≤ q)
    (hQ : ∀ i, (Q i).totalDegree ≤ q) (hreg : field Q 0 ≠ 0) (hγ : IsTrajectory (field Q) γ) :
    order (value P) γ = jetOrder P Q (bound n p q)

end Lax428416.FiniteJets
end

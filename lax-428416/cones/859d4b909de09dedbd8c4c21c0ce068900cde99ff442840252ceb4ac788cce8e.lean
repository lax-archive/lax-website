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

end Lax428416.FiniteJets
end

-- Lax428416.RationalODE
section
namespace Lax428416.RationalODE

open Trajectory PolynomialData PolynomialJets FiniteJets Filter

open scoped Topology

variable {n : ℕ}

/-- Space-time graph of a solution, with time in the last coordinate. -/
noncomputable def graph (x : ℂ → Point ℂ n) (t : ℂ) : Point ℂ (n + 1) :=
  WithLp.toLp 2 (Fin.snoc (α := fun _ => ℂ) (fun i => x t i) t)

/-- An analytic solution germ through zero of the implicit equations
`Sᵢ(x,t) xᵢ'(t) = Qᵢ(x,t)`, with every denominator a unit at the origin. -/
structure IsSolution (S Q : Fin n → Poly ℂ (n + 1)) (x : ℂ → Point ℂ n) : Prop where
  regular : ∀ i, value (S i) 0 ≠ 0
  zero : x 0 = 0
  analytic : AnalyticAt ℂ x 0
  equation : ∀ᶠ t in 𝓝 0, ∀ i, value (S i) (graph x t) * deriv x t i = value (Q i) (graph x t)

section

variable (S Q : Fin n → Poly ℂ (n + 1))

/-- Common denominator for the equations `S i * xᵢ' = Q i`. -/
noncomputable def denominator : Poly ℂ (n + 1) := ∏ i, S i

/-- Polynomial field on space and time. The last component is the speed of
the original time variable in the new parameter. -/
noncomputable def clearedField : Fin (n + 1) → Poly ℂ (n + 1) :=
  Fin.lastCases (denominator S) (fun i => Q i * ∏ j ∈ Finset.univ.erase i, S j)

end

/-- Formula (7) for the cleared vector field. The positive degree parameter
also covers constant equations and the empty system. -/
def odeBound (n p q : ℕ) : ℕ := bound (n + 1) p (max 1 (n * q))

variable {p q μ : ℕ} {S Q : Fin n → Poly ℂ (n + 1)} {x : ℂ → Point ℂ n}

axiom order_eq_jetOrder (h : IsSolution S Q x) (P : Poly ℂ (n + 1))
    (hP : P.totalDegree ≤ p) (hS : ∀ i, (S i).totalDegree ≤ q) (hQ : ∀ i, (Q i).totalDegree ≤ q) :
    order (value P) (graph x) = jetOrder P (clearedField S Q) (odeBound n p q)

end Lax428416.RationalODE
end

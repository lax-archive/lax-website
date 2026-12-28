-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.IteratedDeriv.Defs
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

-- Lax428416.FlowJets
section
namespace Lax428416.FlowJets

open Trajectory PolynomialData PolynomialJets

axiom atOrigin {𝕜 : Type*} [RCLike 𝕜] {n : ℕ} (P : Poly 𝕜 n) (Q : Fin n → Poly 𝕜 n)
    (γ : 𝕜 → Point 𝕜 n) (hγ : IsTrajectory (field Q) γ) (j : ℕ) :
    iteratedDeriv j (fun t => value P (γ t)) 0 = value ((derivative Q)^[j] P) 0

end Lax428416.FlowJets
end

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
end Lax428416.Trajectory
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData

open Trajectory

open scoped BigOperators

abbrev Poly (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := MvPolynomial (Fin n) 𝕜

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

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

axiom degree_le {p q : ℕ} (Q : Fin n → Poly 𝕜 n) (P : Poly 𝕜 n)
    (hp : P.totalDegree ≤ p) (hq : 1 ≤ q) (hQ : ∀ i, (Q i).totalDegree ≤ q) (k : ℕ) :
    ((derivative Q)^[k] P).totalDegree ≤ p + k * (q - 1)

end Lax428416.PolynomialJets
end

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
end Lax428416.PolynomialJets
end

-- Lax428416.FiniteJets
section
namespace Lax428416.FiniteJets
end Lax428416.FiniteJets
end

-- Lax428416.RationalODE
section
namespace Lax428416.RationalODE

open Trajectory PolynomialData PolynomialJets FiniteJets Filter

open scoped Topology

variable {n : ℕ}

section

variable (S Q : Fin n → Poly ℂ (n + 1))

/-- Common denominator for the equations `S i * xᵢ' = Q i`. -/
noncomputable def denominator : Poly ℂ (n + 1) := ∏ i, S i

/-- Polynomial field on space and time. The last component is the speed of
the original time variable in the new parameter. -/
noncomputable def clearedField : Fin (n + 1) → Poly ℂ (n + 1) :=
  Fin.lastCases (denominator S) (fun i => Q i * ∏ j ∈ Finset.univ.erase i, S j)

end

variable {p q μ : ℕ} {S Q : Fin n → Poly ℂ (n + 1)} {x : ℂ → Point ℂ n}

end Lax428416.RationalODE
end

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

/-- Space-time graph of a solution, with time in the last coordinate. -/
noncomputable def graph (x : ℂ → Point ℂ n) (t : ℂ) : Point ℂ (n + 1) :=
  WithLp.toLp 2 (Fin.snoc (α := fun _ => ℂ) (fun i => x t i) t)

section

variable (S Q : Fin n → Poly ℂ (n + 1))

end

variable {p q μ : ℕ} {S Q : Fin n → Poly ℂ (n + 1)} {x : ℂ → Point ℂ n}

end Lax428416.RationalODE
end

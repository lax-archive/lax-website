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

end Lax428416.Trajectory
end

-- Lax428416.NoetherianChain
section
namespace Lax428416.NoetherianChain
end Lax428416.NoetherianChain
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData
end Lax428416.PolynomialData
end

-- Lax428416.GraphLift
section
namespace Lax428416.GraphLift

open Trajectory NoetherianChain PolynomialData MvPolynomial Filter

open scoped Topology BigOperators

variable {𝕜 : Type*} [RCLike 𝕜] {n m : ℕ}

noncomputable def graph (f : Fin m → Point 𝕜 n → 𝕜) (x : Point 𝕜 n) : Point 𝕜 (n + m) :=
  WithLp.toLp 2 (Fin.addCases (fun j => x j) (fun i => f i x - f i 0))

end Lax428416.GraphLift
end

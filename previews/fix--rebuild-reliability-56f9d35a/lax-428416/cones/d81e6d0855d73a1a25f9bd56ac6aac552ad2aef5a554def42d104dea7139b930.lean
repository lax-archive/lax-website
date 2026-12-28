-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.VectorField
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

-- Lax428416.BracketFiltration
section
namespace Lax428416.BracketFiltration

open Trajectory

variable {ι 𝕜 : Type*} [RCLike 𝕜] {n : ℕ}
  (V : ι → Point 𝕜 n → Point 𝕜 n)

open scoped BigOperators

def nonholonomyBound (n d q : ℕ) : ℕ :=
  if d = 2 then
    1 + 2 ^ (2 * n - 1) * q ^ (2 * n) *
      ∑ j ∈ Finset.range n, (j + 2) ^ (2 * n)
  else
    2 ^ (d - 2) * (1 + 2 ^ (2 * n * (d - 2) - 2) * q ^ (2 * n) *
      ∑ j ∈ Finset.range n, (j + 4) ^ (2 * n))

end Lax428416.BracketFiltration
end

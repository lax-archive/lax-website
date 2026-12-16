-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

noncomputable def lieJet (ξ : Point 𝕜 n → Point 𝕜 n)
    (P : Point 𝕜 n → 𝕜) : ℕ → Point 𝕜 n → 𝕜
  | 0 => P
  | j + 1 => fun x => fderiv 𝕜 (lieJet ξ P j) x (ξ x)

end Lax428416.Trajectory
end

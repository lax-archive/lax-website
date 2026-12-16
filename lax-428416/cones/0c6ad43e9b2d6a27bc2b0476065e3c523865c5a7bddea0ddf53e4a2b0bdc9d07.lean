-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.Homotopy.Equiv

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

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

noncomputable def jets (ξ : Point ℂ n → Point ℂ n) (F : Point ℂ n × ℂ → ℂ)
    (k : ℕ) : Family n k :=
  fun (x, ε) j => lieJet ξ (fun y => F (y, ε)) j.val x

end Lax428416.MilnorFiber
end

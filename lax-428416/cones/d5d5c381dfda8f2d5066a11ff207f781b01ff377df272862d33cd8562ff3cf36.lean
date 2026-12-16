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
import Mathlib.MeasureTheory.Measure.Lebesgue.Complex
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.PencilTransversality
section
namespace Lax428416.PencilTransversality

open Trajectory MilnorFiber MeasureTheory Filter

open scoped Topology

noncomputable def family {n : ℕ} (P : Point ℂ n → ℂ) (b : Fin n → Point ℂ n → ℂ)
    (c : Fin n → ℂ) (u : Point ℂ n × ℂ) : ℂ := P u.1 + u.2 * ∑ i, c i * b i u.1

end Lax428416.PencilTransversality
end

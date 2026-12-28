-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.IteratedDeriv.Defs
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.CWComplex.Classical.Basic
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.CellEuler
section
namespace Lax428416.CellEuler
end Lax428416.CellEuler
end

-- Lax428416.PreparedProjection
section
namespace Lax428416.PreparedProjection

open Trajectory MilnorFiber CellEuler Polynomial Filter

open scoped Topology

def timeZeros (f : ℂ → ℂ) (r : ℝ) (j : ℕ) : Type :=
  {z : ℂ // z ∈ Metric.ball 0 r ∧ ∀ i ≤ j, iteratedDeriv i f z = 0}

end Lax428416.PreparedProjection
end

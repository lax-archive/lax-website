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
end Lax428416.Trajectory
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

noncomputable def euler (X : Type) [TopologicalSpace X] : ℤ :=
  (((AlgebraicTopology.singularChainComplexFunctor (ModuleCat.{0} ℚ)).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X)).homologyEulerChar

end Lax428416.MilnorFiber
end

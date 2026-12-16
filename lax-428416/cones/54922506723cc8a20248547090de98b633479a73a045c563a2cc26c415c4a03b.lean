-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.Algebra.MvPolynomial.Degrees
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
end Lax428416.MilnorFiber
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData
end Lax428416.PolynomialData
end

-- Lax428416.LocalBettiBound
section
namespace Lax428416.LocalBettiBound

open Trajectory MilnorFiber PolynomialData

noncomputable def betti (X : Type) [TopologicalSpace X] (j : ℕ) : ℕ :=
  Module.finrank ℚ (((AlgebraicTopology.singularHomologyFunctor (ModuleCat.{0} ℚ) j).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X))

end Lax428416.LocalBettiBound
end

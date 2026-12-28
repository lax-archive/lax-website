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

-- Lax428416.WeierstrassCells
section
namespace Lax428416.WeierstrassCells

open Trajectory MilnorFiber CellEuler Polynomial

noncomputable def rootsAbove (P : Polynomial ℂ) (j : ℕ) : Finset ℂ := by
  classical
  exact P.roots.toFinset.filter (fun z => j < P.rootMultiplicity z)

end Lax428416.WeierstrassCells
end

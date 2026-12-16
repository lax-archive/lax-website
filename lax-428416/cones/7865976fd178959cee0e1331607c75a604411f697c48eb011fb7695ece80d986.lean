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
import Mathlib.Topology.CWComplex.Classical.Basic
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.CellEuler
section
namespace Lax428416.CellEuler
end Lax428416.CellEuler
end

-- Lax428416.CellularHomology
section
namespace Lax428416.CellularHomology

open CategoryTheory CellEuler

noncomputable abbrev singularChains (X : Type) [TopologicalSpace X] : ChainComplex (ModuleCat.{0} ℚ) ℕ :=
  ((AlgebraicTopology.singularChainComplexFunctor (ModuleCat.{0} ℚ)).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X)

end Lax428416.CellularHomology
end

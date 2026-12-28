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
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Complex
import Mathlib.Order.Filter.Germ.Basic
import Mathlib.Topology.CWComplex.Classical.Basic
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory
end Lax428416.Trajectory
end

-- Lax428416.LocalMultiplicity
section
namespace Lax428416.LocalMultiplicity
end Lax428416.LocalMultiplicity
end

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.HyperplaneSection
section
namespace Lax428416.HyperplaneSection

open Trajectory MilnorFiber LocalMultiplicity MeasureTheory

open scoped BigOperators

variable {n k : ℕ}

abbrev Covector (n : ℕ) := Fin n → ℂ

end Lax428416.HyperplaneSection
end

-- Lax428416.PolarFormula
section
namespace Lax428416.PolarFormula

open Trajectory MilnorFiber HyperplaneSection LocalMultiplicity MeasureTheory

open scoped BigOperators

variable {n : ℕ}

abbrev Flag (n : ℕ) := Fin (n - 1) → Covector n

def formAt (L : Flag n) (j : ℕ) : Covector n :=
  if h : j < n - 1 then L ⟨j, h⟩ else 0

end Lax428416.PolarFormula
end

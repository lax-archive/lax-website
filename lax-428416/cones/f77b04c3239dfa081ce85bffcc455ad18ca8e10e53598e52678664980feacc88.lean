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

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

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

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

end Lax428416.MilnorFiber
end

-- Lax428416.HyperplaneSection
section
namespace Lax428416.HyperplaneSection

open Trajectory MilnorFiber LocalMultiplicity MeasureTheory

open scoped BigOperators

variable {n k : ℕ}

abbrev Covector (n : ℕ) := Fin n → ℂ

def linearForm (c : Covector n) (x : Point ℂ n) : ℂ := ∑ j, c j * x j

def appendForm (F : Family n k) (c : Covector n) : Family n (k + 1) :=
  fun u => Fin.snoc (F u) (linearForm c u.1)

def equations (F : Family n k) (ε : ℂ) : Set (Point ℂ n → ℂ) :=
  Set.range fun j => fun x => F (x, ε) j

noncomputable def polarEquations (F : Family n k) (c : Covector n) (ε : ℂ) :
    Set (Point ℂ n → ℂ) :=
  equations F ε ∪ Set.range fun cols : Fin (k + 1) → Fin n =>
    fun x => Matrix.det (fun i j => fderiv ℂ (fun y => appendForm F c (y, ε) i) x
      (EuclideanSpace.single (cols j) 1) : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ)

end Lax428416.HyperplaneSection
end

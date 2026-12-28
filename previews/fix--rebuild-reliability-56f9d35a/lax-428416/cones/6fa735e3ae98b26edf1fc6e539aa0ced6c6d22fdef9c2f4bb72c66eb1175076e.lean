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

noncomputable def lieJet (ξ : Point 𝕜 n → Point 𝕜 n)
    (P : Point 𝕜 n → 𝕜) : ℕ → Point 𝕜 n → 𝕜
  | 0 => P
  | j + 1 => fun x => fderiv 𝕜 (lieJet ξ P j) x (ξ x)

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

noncomputable def jets (ξ : Point ℂ n → Point ℂ n) (F : Point ℂ n × ℂ → ℂ)
    (k : ℕ) : Family n k :=
  fun (x, ε) j => lieJet ξ (fun y => F (y, ε)) j.val x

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

-- Lax428416.PolarFormula
section
namespace Lax428416.PolarFormula

open Trajectory MilnorFiber HyperplaneSection LocalMultiplicity MeasureTheory

open scoped BigOperators

variable {n : ℕ}

abbrev Flag (n : ℕ) := Fin (n - 1) → Covector n

def formAt (L : Flag n) (j : ℕ) : Covector n :=
  if h : j < n - 1 then L ⟨j, h⟩ else 0

def sectionFamily {k : ℕ} (G : Family n k) (L : Flag n) (s : ℕ) : Family n (k + s) :=
  fun u => Fin.addCases (G u) (fun j : Fin s => linearForm (formAt L j.val) u.1)

def countingSystem {k : ℕ} (G : Family n k) (L : Flag n) (i : ℕ) (ε : ℂ) :
    Set (Point ℂ n → ℂ) :=
  let s := n - k - i
  let Y := sectionFamily G L s
  if i = 0 then equations Y ε else polarEquations Y (formAt L s) ε

end Lax428416.PolarFormula
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData

open Trajectory

open scoped BigOperators

abbrev Poly (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := MvPolynomial (Fin n) 𝕜

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

noncomputable def value (P : Poly 𝕜 n) (x : Point 𝕜 n) : 𝕜 :=
  MvPolynomial.eval (fun i => x i) P

noncomputable def field (Q : Fin n → Poly 𝕜 n) (x : Point 𝕜 n) : Point 𝕜 n :=
  WithLp.toLp 2 (fun i => value (Q i) x)

end Lax428416.PolynomialData
end

-- Lax428416.AlgebraicPolarEquations
section
namespace Lax428416.AlgebraicPolarEquations

open Trajectory PolynomialData MilnorFiber PolarFormula

axiom polynomialEquations {n : ℕ} (Q : Fin n → Poly ℂ n)
    (F : Point ℂ n × ℂ → ℂ) (ε : ℂ) (P : Poly ℂ n)
    (hP : (fun x => F (x, ε)) = value P) (L : Flag n) (k i : ℕ) :
    ∀ f ∈ countingSystem (jets (field Q) F k) L i ε, ∃ A : Poly ℂ n, f = value A

end Lax428416.AlgebraicPolarEquations
end

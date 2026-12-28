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

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber

open Trajectory Filter

open scoped Topology

variable {n k : ℕ}

abbrev Family (n k : ℕ) := Point ℂ n × ℂ → Fin k → ℂ

def nearby (p : ℝ → ℂ → Prop) : Prop :=
  ∀ᶠ δ : ℝ in 𝓝[>] 0, ∀ᶠ ε : ℂ in 𝓝[≠] 0, p δ ε

def fiber (F : Family n k) (δ : ℝ) (ε : ℂ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ F (x, ε) = 0}

def regular (F : Family n k) (δ : ℝ) (ε : ℂ) : Prop :=
  ∀ x ∈ fiber F δ ε, Function.Surjective (fderiv ℂ (fun y => F (y, ε)) x)

end Lax428416.MilnorFiber
end

-- Lax428416.CellEuler
section
namespace Lax428416.CellEuler

open MilnorFiber

def HasCells (X A : Type) [TopologicalSpace X] (dimension : A → ℕ) : Prop :=
  ∃ (T : TopCat.{0}) (_ : T2Space T) (C : Topology.CWComplex (Set.univ : Set T)),
    Nonempty (ContinuousMap.HomotopyEquiv X T) ∧
    ∀ j, Nonempty (C.cell j ≃ {a : A // dimension a = j})

end Lax428416.CellEuler
end

-- Lax428416.LocalMultiplicity
section
namespace Lax428416.LocalMultiplicity

open Trajectory Filter

open scoped Topology

variable {n : ℕ}

def analyticGerms (x : Point ℂ n) : Submodule ℂ (Germ (𝓝 x) ℂ) where
  carrier := {u | ∃ f : Point ℂ n → ℂ, AnalyticAt ℂ f x ∧ Germ.ofFun f = u}
  zero_mem' := ⟨0, analyticAt_const, rfl⟩
  add_mem' := by
    rintro u v ⟨f, hf, rfl⟩ ⟨g, hg, rfl⟩
    exact ⟨f + g, hf.add hg, rfl⟩
  smul_mem' := by
    rintro c u ⟨f, hf, rfl⟩
    exact ⟨c • f, analyticAt_const.smul hf, rfl⟩

noncomputable def localLength (eqs : Set (Point ℂ n → ℂ)) (x : Point ℂ n) : ℕ :=
  let relations := Submodule.span ℂ {u : analyticGerms x |
    ∃ f ∈ eqs, ∃ a : Point ℂ n → ℂ, AnalyticAt ℂ a x ∧
      (u : Germ (𝓝 x) ℂ) = Germ.ofFun (fun y => a y * f y)}
  Module.finrank ℂ ((analyticGerms x) ⧸ relations)

def zeroSet (eqs : Set (Point ℂ n → ℂ)) (δ : ℝ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ ∀ f ∈ eqs, f x = 0}

noncomputable def zeroCount (eqs : Set (Point ℂ n → ℂ)) (δ : ℝ) : ℕ :=
  ∑ᶠ x : zeroSet eqs δ, localLength eqs x.val

end Lax428416.LocalMultiplicity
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

-- Lax428416.FlagCells
section
namespace Lax428416.FlagCells

open Trajectory MilnorFiber PolarFormula LocalMultiplicity CellEuler MeasureTheory

axiom genericFlag {n k : ℕ} (G : Family n k) (hk₀ : 0 < k) (hk : k ≤ n)
    (hG : AnalyticAt ℂ G 0) (hs : nearby (regular G)) :
    ∀ᵐ L : Flag n, ∃ ν : ℕ → ℕ,
      (∀ i ≤ n - k, nearby fun δ ε =>
        let eqs := countingSystem G L i ε
        (zeroSet eqs δ).Finite ∧ zeroCount eqs δ = ν i) ∧
      nearby fun δ ε => HasCells (fiber G δ ε)
        ((i : Fin (n - k + 1)) × Fin (ν i.val)) (fun t => t.1.val)

end Lax428416.FlagCells
end

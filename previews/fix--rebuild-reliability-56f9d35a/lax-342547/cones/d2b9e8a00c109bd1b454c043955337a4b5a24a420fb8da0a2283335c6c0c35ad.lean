-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Matrix.Block
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.LinearAlgebra.Dimension.Free
import Mathlib.LinearAlgebra.Dimension.LinearMap
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Finsupp.LSum
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Bilinear
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Projection
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.LinearAlgebra.Quotient.Defs
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic.DeriveFintype

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.Walsh
section
namespace Lax342547.Walsh

open Lax342547.MomentSpace

noncomputable def sign (z : Binary) : ℝ := if z = 0 then 1 else -1

end Lax342547.Walsh
end

-- Lax342547.PushforwardWalsh
section
namespace Lax342547.PushforwardWalsh

open Lax342547.MomentSpace Lax342547.Walsh

noncomputable def push {Ω X : Type} [Fintype Ω] (ρ : Ω → ℝ) (image : Ω → X) (x : X) : ℝ := by
  classical
  exact ∑ ω, if image ω = x then ρ ω else 0

end Lax342547.PushforwardWalsh
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.CoefficientPhase
section
namespace Lax342547.CoefficientPhase

open Lax342547.MomentSpace Lax342547.Walsh

noncomputable def coefficientPair {I J N : Type} [Fintype I] [Fintype J] [Fintype N]
    (C : Matrix I J Binary) (X : Matrix N I Binary) (Y : Matrix N J Binary) : Binary :=
  ∑ i, ∑ j, C i j * (X.transpose * Y) i j

noncomputable def factorImage {I R N : Type} [Fintype I]
    (A : Matrix I R Binary) (X : Matrix N I Binary) : R × N → Binary :=
  fun rn => (X * A) rn.2 rn.1

end Lax342547.CoefficientPhase
end

-- Lax342547.RetainedCharacters
section
namespace Lax342547.RetainedCharacters
end Lax342547.RetainedCharacters
end

-- Lax342547.ComponentCharacters
section
namespace Lax342547.ComponentCharacters

open Lax342547.ConcreteGeometry

open Lax342547.MomentSpace Lax342547.Walsh Lax342547.CoefficientPhase

open Lax342547.PushforwardWalsh Lax342547.RetainedCharacters

noncomputable def blockImage {Axis N : Type} {I R : Axis → Type}
    [Fintype N] [∀ a, Fintype (I a)]
    (A : ∀ a, Matrix (I a) (R a) Binary) (X : ∀ a, Matrix N (I a) Binary) :
    ((Σ a, R a) × N) → Binary := fun v => factorImage (A v.1.1) (X v.1.1) (v.1.2,v.2)

axiom component_character_bound {ΩA ΩB Axis N : Type} {I R : Axis → Type}
    [Fintype ΩA] [Fintype ΩB] [Fintype Axis] [Fintype N]
    [∀ a, Fintype (I a)] [∀ a, Fintype (R a)]
    (α : ΩA → ℝ) (β : ΩB → ℝ)
    (X : ΩA → ∀ a, Matrix N (I a) Binary) (Y : ΩB → ∀ a, Matrix N (I a) Binary)
    (A B : ∀ a, Matrix (I a) (R a) Binary) (c : Binary)
    (hα : ∀ x, 0 ≤ α x) (hβ : ∀ y, 0 ≤ β y)
    (hαsum : ∑ x, α x ≤ 1) (hβsum : ∑ y, β y ≤ 1)
    (hcapA : ∀ x, push α (fun ω => blockImage A (X ω)) x ≤
      (2 : ℝ)^(-(95/100 : ℝ)*((∑ a, Fintype.card (R a))*Fintype.card N)))
    (hcapB : ∀ y, push β (fun ω => blockImage B (Y ω)) y ≤
      (2 : ℝ)^(-(95/100 : ℝ)*((∑ a, Fintype.card (R a))*Fintype.card N))) :
    |∑ x, ∑ y, α x * β y * sign ((∑ a,
      coefficientPair (A a * (B a).transpose) (X x a) (Y y a)) + c)| ≤
      (2 : ℝ)^(-(45/100 : ℝ)*((∑ a, Fintype.card (R a))*Fintype.card N))

end Lax342547.ComponentCharacters
end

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
import Mathlib.Data.Finset.Union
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
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic.DeriveFintype

-- Lax342547.CollisionPruning
section
namespace Lax342547.CollisionPruning
end Lax342547.CollisionPruning
end

-- Lax342547.PushforwardWalsh
section
namespace Lax342547.PushforwardWalsh
end Lax342547.PushforwardWalsh
end

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages

open Lax342547.PushforwardWalsh

noncomputable def cellMass {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) (C : Ω → Prop) : ℝ := by
  classical
  exact ∑ ω, if C ω then ρ ω else 0

noncomputable def conditionalLaw {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) (C : Ω → Prop) : Ω → ℝ := by
  classical
  exact fun ω => (if C ω then ρ ω else 0) / cellMass ρ C

end Lax342547.RetainedImages
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging

open Lax342547.RetainedImages Lax342547.CollisionPruning

noncomputable def pairEventMass {ΩA ΩB : Type} [Fintype ΩA] [Fintype ΩB]
    (α : ΩA → ℝ) (β : ΩB → ℝ) (H : ΩA → ΩB → Prop) : ℝ := by
  classical
  exact ∑ a, ∑ b, if H a b then α a * β b else 0

noncomputable def recordMass {Ω C : Type} [Fintype Ω]
    (ρ : Ω → ℝ) (record : Ω → C) (accept : Ω → Prop) (c : C) : ℝ :=
  cellMass ρ (fun ω => accept ω ∧ record ω = c)

noncomputable def retainedPairs {C D : Type} [Fintype C] [Fintype D]
    (massA : C → ℝ) (massB : D → ℝ) (valid : C → D → Prop) (τ : ℝ) : ℝ := by
  classical
  exact ∑ c, ∑ d, if valid c d ∧ τ ≤ massA c ∧ τ ≤ massB d then massA c * massB d else 0

end Lax342547.CellAveraging
end

-- Lax342547.ParameterCellAveraging
section
namespace Lax342547.ParameterCellAveraging

open Lax342547.CellAveraging Lax342547.RetainedImages

noncomputable def average {A B : Type} [Fintype A] [Fintype B]
    (p : A → ℝ) (q : B → ℝ) (f : A → B → ℝ) : ℝ := ∑ x, ∑ y, p x * q y * f x y

axiom average_cell_pair_lower {A B ΩA ΩB C D : Type}
    [Fintype A] [Fintype B] [Fintype ΩA] [Fintype ΩB] [Fintype C] [Fintype D]
    (p : A → ℝ) (q : B → ℝ) (α : ΩA → ℝ) (β : ΩB → ℝ)
    (recordA : A → B → ΩA → C) (recordB : B → A → ΩB → D)
    (acceptA : A → ΩA → Prop) (acceptB : B → ΩB → Prop)
    (valid : A → B → C → D → Prop) (H : ΩA → ΩB → Prop) (τ ε : ℝ)
    (hp : ∀ x, 0 ≤ p x) (hq : ∀ y, 0 ≤ q y)
    (hpsum : ∑ x, p x = 1) (hqsum : ∑ y, q y = 1)
    (hα : ∀ a, 0 ≤ α a) (hβ : ∀ b, 0 ≤ β b) (hτ : 0 < τ)
    (hloc : ∀ x y c d, valid x y c d → τ ≤ recordMass α (recordA x y) (acceptA x) c →
      τ ≤ recordMass β (recordB y x) (acceptB y) d → ε ≤
        pairEventMass (conditionalLaw α (fun a => acceptA x a ∧ recordA x y a = c))
          (conditionalLaw β (fun b => acceptB y b ∧ recordB y x b = d)) H) :
    ε * average p q (fun x y => retainedPairs (recordMass α (recordA x y) (acceptA x))
      (recordMass β (recordB y x) (acceptB y)) (valid x y) τ) ≤ pairEventMass α β H

end Lax342547.ParameterCellAveraging
end

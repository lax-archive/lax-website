-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.Function
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.List.Basic
import Mathlib.Data.Matrix.Block
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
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
import Mathlib.Logic.Relation
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic
import Mathlib.Tactic.DeriveFintype
import Mathlib.Topology.Instances.Real.Lemmas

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

end Lax342547.RetainedImages
end

-- Lax342547.RelativeEntropy
section
namespace Lax342547.RelativeEntropy

open scoped BigOperators

def Probability {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) : Prop :=
  (∀ x, 0 ≤ ρ x) ∧ ∑ x, ρ x = 1

end Lax342547.RelativeEntropy
end

-- Lax342547.UnitLaws
section
namespace Lax342547.UnitLaws

open Lax342547.RelativeEntropy

open scoped BigOperators

def Feasible {Ω : Type} [Fintype Ω] (μ : Ω → ℝ) (R : Ω → Ω → Prop)
    (M κ : ℝ) (ρ : Ω × Ω → ℝ) : Prop :=
  Probability ρ ∧ (∀ x, (∑ y, ρ (x,y)) ≤ M*μ x) ∧
    (∀ y, (∑ x, ρ (x,y)) ≤ M*μ y) ∧
    (∀ xy, ρ xy ≤ κ*(μ xy.1*μ xy.2)) ∧ (∀ xy, ¬ R xy.1 xy.2 → ρ xy = 0)

end Lax342547.UnitLaws
end

-- Lax342547.ContainerLaws
section
namespace Lax342547.ContainerLaws

open Lax342547.RelativeEntropy Lax342547.RetainedImages

open scoped BigOperators

noncomputable def neighborMass {U : Type} [Fintype U] (ρ : U → ℝ) (H : U → U → Prop) (v : U) : ℝ :=
  cellMass ρ (H v)

noncomputable def conflictMass {U : Type} [Fintype U] (ρ : U → ℝ) (H : U → U → Prop) : ℝ :=
  ∑ v, ρ v * neighborMass ρ H v

end Lax342547.ContainerLaws
end

-- Lax342547.CollisionPruning
section
namespace Lax342547.CollisionPruning
end Lax342547.CollisionPruning
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging

open Lax342547.RetainedImages Lax342547.CollisionPruning

noncomputable def pairEventMass {ΩA ΩB : Type} [Fintype ΩA] [Fintype ΩB]
    (α : ΩA → ℝ) (β : ΩB → ℝ) (H : ΩA → ΩB → Prop) : ℝ := by
  classical
  exact ∑ a, ∑ b, if H a b then α a * β b else 0

end Lax342547.CellAveraging
end

-- Lax342547.UnitContainers
section
namespace Lax342547.UnitContainers

open Lax342547.RelativeEntropy Lax342547.UnitLaws Lax342547.ContainerLaws

open Lax342547.RetainedImages Lax342547.CellAveraging

axiom unit_container_family {Ω : Type} [Fintype Ω] [Nonempty Ω]
    (μ : Ω → ℝ) (R₀ : Ω → Ω → Prop) (H : (Ω × Ω) → (Ω × Ω) → Prop)
    (M κ ε : ℝ) (L : ℕ) (hμ : Probability μ) (hμpos : ∀ x, 0 < μ x)
    (hM : 0 < M) (hκ : 0 < κ) (hε : 0 < ε) (hε1 : ε < 1)
    (hL : Real.log κ/(-Real.log (1-ε))+1 ≤ L)
    (hsuper : ∀ ρ, Feasible μ R₀ M κ ρ → ε ≤ conflictMass ρ H) :
    ∃ C : Finset (Finset (Ω × Ω)),
      C.card ≤ (Fintype.card Ω^2+1)^L ∧
      (∀ R ∈ C, ∃ S : Ω → Prop, ∃ E : Ω → Ω → Prop,
        cellMass μ S < 1/M ∧ pairEventMass μ μ E < 1/κ ∧
        (∀ x y, R₀ x y → (x,y) ∈ R → S x ∨ S y ∨ E x y)) ∧
      (∀ I : Finset (Ω × Ω), (∀ x ∈ I, ∀ y ∈ I, ¬ H x y) → ∃ R ∈ C, I ⊆ R)

end Lax342547.UnitContainers
end

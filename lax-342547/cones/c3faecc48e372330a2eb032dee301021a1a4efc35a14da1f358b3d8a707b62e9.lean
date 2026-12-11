-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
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
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.LinearAlgebra.Dimension.LinearMap
import Mathlib.LinearAlgebra.Dimension.StrongRankCondition
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Finsupp.LSum
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.LinearIndependent.Defs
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
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace
end Lax342547.MomentSpace
end

-- Lax342547.RelativeEntropy
section
namespace Lax342547.RelativeEntropy

open scoped BigOperators

def Probability {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) : Prop :=
  (∀ x, 0 ≤ ρ x) ∧ ∑ x, ρ x = 1

end Lax342547.RelativeEntropy
end

-- Lax342547.SmallSliceRank
section
namespace Lax342547.SmallSliceRank
end Lax342547.SmallSliceRank
end

-- Lax342547.SyntheticRankTransfer
section
namespace Lax342547.SyntheticRankTransfer

noncomputable section

open Lax342547.MomentSpace Lax342547.SmallSliceRank Lax342547.RelativeEntropy

open scoped BigOperators

set_option backward.isDefEq.respectTransparency false

def indicator {Ω : Type} (C : Ω → Prop) (ω : Ω) : ℝ := by
  classical
  exact if C ω then 1 else 0

def eventMean {Ω : Type} [Fintype Ω] (μ : Ω → ℝ) (C : Ω → Prop) : ℝ :=
  ∑ ω,μ ω*indicator C ω

axiom transferred_incompatible_events {J Ω : Type} [Fintype J] [Fintype Ω]
    (A : J → Type) [∀ j,Fintype (A j)]
    (μ : Ω → ℝ) (hμ : Probability μ) (C : J → Ω → Prop)
    (hincompatible : ∀ ω,¬∀ j,C j ω)
    (ρ σ F : ∀ j,A j → ℝ) (hσ : ∀ j,Probability (σ j))
    (L ε η : J → ℝ) (hL : ∀ j,0 ≤ L j)
    (hcap : ∀ j o,σ j o ≤ L j*ρ j o)
    (hvar : ∀ j,(∑ o,ρ j o*(F j o-eventMean μ (C j))^2) ≤ ε j)
    (hsuccess : ∀ j,1-η j ≤ ∑ o,σ j o*F j o) :
    1 ≤ ∑ j : J,(η j+Real.sqrt (L j*ε j))

end

end Lax342547.SyntheticRankTransfer
end

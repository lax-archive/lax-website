-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Probability.ProbabilityMassFunction.Constructions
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

-- Lax342547.EmpiricalVariance
section
namespace Lax342547.EmpiricalVariance

open Lax342547.RelativeEntropy Lax342547.RetainedImages

open scoped BigOperators

axiom empirical_variance {Ω A : Type} [Fintype Ω] [Fintype A]
    (ρ : Ω → ℝ) (κ : A → ℝ) (F : Ω → A → ℝ) (good : A → A → Prop)
    (m ε δ : ℝ) (hρ : Probability ρ) (hκ : Probability κ)
    (hf : ∀ ω a,|F ω a| ≤ 1) (hm : |m| ≤ 1) (hε : 0 ≤ ε)
    (hmean : ∀ a b,good a b → (∑ ω,ρ ω*F ω a) = m ∧ (∑ ω,ρ ω*F ω b) = m)
    (hpair : ∀ a b,good a b → |(∑ ω,ρ ω*F ω a*F ω b)-m^2| ≤ ε)
    (hbad : cellMass (fun ab : A × A => κ ab.1*κ ab.2) (fun ab => ¬ good ab.1 ab.2) ≤ δ) :
    (∑ ω,ρ ω*((∑ a,κ a*F ω a)-m)^2) ≤ ε+4*δ

end Lax342547.EmpiricalVariance
end

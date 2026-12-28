-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.BigOperators.Group.List
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.Sort
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Prod
import Mathlib.Logic.Equiv.Set
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic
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
end Lax342547.RelativeEntropy
end

-- Lax342547.InjectionUnion
section
namespace Lax342547.InjectionUnion

open Lax342547.RelativeEntropy Lax342547.RetainedImages

open scoped BigOperators

axiom inverse_polynomial_relative_union {A B J : Type} [Fintype A] [Fintype B] [Fintype J]
    (α : A → ℝ) (β : B → ℝ) (accept : A → B → Prop) (F : J → A → B → Prop)
    (N c : ℕ) (ε : ℝ) (hJ : 0 < Fintype.card J) (hε : 0 ≤ ε)
    (hα : ∀ a,0 ≤ α a) (hβ : ∀ b,0 ≤ β b)
    (haccept : 1/(N : ℝ)^c ≤ cellMass (fun p : A × B => α p.1*β p.2) (fun p => accept p.1 p.2))
    (hF : ∀ j,(∑ b,β b*cellMass α (fun a => accept a b ∧ F j a b)) ≤
      (ε/(2*Fintype.card J))*(∑ b,β b*cellMass α (fun a => accept a b))+
        (1/(2 : ℝ)^(N/100)+1/(2 : ℝ)^N))
    (htail : (Fintype.card J : ℝ)*(1/(2 : ℝ)^(N/100)+1/(2 : ℝ)^N) ≤ (ε/2)/(N : ℝ)^c) :
    cellMass (fun p : A × B => α p.1*β p.2) (fun p => accept p.1 p.2 ∧ ∃ j,F j p.1 p.2) ≤
      ε*cellMass (fun p : A × B => α p.1*β p.2) (fun p => accept p.1 p.2)

end Lax342547.InjectionUnion
end

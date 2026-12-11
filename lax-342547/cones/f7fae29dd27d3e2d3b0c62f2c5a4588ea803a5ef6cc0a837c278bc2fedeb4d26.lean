-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Order.BigOperators.Group.List
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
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

open scoped BigOperators

def Probability {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) : Prop :=
  (∀ x, 0 ≤ ρ x) ∧ ∑ x, ρ x = 1

end Lax342547.RelativeEntropy
end

-- Lax342547.FiniteSampling
section
namespace Lax342547.FiniteSampling

open Lax342547.RelativeEntropy Lax342547.RetainedImages

open scoped BigOperators

noncomputable def productLaw {ι Ω : Type} [Fintype ι] (μ : ι → Ω → ℝ) (sample : ι → Ω) : ℝ :=
  ∏ i, μ i (sample i)

end Lax342547.FiniteSampling
end

-- Lax342547.GreedySpans
section
namespace Lax342547.GreedySpans
end Lax342547.GreedySpans
end

-- Lax342547.CoverClasses
section
namespace Lax342547.CoverClasses

def JoinClosed {K V : Type} [Field K] [AddCommGroup V] [Module K V]
    (P : Submodule K V → Prop) : Prop :=
    P ⊥ ∧ ∀ S T, P S → P T → P (S ⊔ T)

end Lax342547.CoverClasses
end

-- Lax342547.CoverProjection
section
namespace Lax342547.CoverProjection

open Lax342547.GreedySpans

open scoped BigOperators

noncomputable def projection {K V W : Type} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] (M : V →ₗ[K] W)
    (S : Submodule K W) (T : Submodule K (Module.Dual K V)) :
    T.dualCoannihilator →ₗ[K] (W ⧸ S) := S.mkQ.comp (M.comp T.dualCoannihilator.subtype)

end Lax342547.CoverProjection
end

-- Lax342547.NoCoverRank
section
namespace Lax342547.NoCoverRank

open Lax342547.CoverProjection Lax342547.CoverClasses

open Lax342547.RelativeEntropy Lax342547.FiniteSampling Lax342547.RetainedImages

open scoped BigOperators

axiom no_cover_rank_probability {K V W ι Ω : Type} [Field K]
    [Fintype ι] [DecidableEq ι] [Fintype Ω]
    [AddCommGroup V] [Module K V] [AddCommGroup W] [Module K W]
    [FiniteDimensional K V] [FiniteDimensional K W]
    (μ : Ω → ℝ) (M : Ω → V →ₗ[K] W) (P : Submodule K W → Prop)
    (Q : Submodule K (Module.Dual K V) → Prop) (r p : ℝ) (k n : ℕ)
    (hμ : Probability μ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (hr : 0 ≤ r)
    (hM : ∀ x, (Module.finrank K (LinearMap.range (M x)) : ℝ) ≤ r)
    (hP : JoinClosed P) (hQ : JoinClosed Q)
    (hPC : ∀ x, P (LinearMap.range (M x))) (hQR : ∀ x, Q (LinearMap.range (M x).dualMap))
    (hcard : Fintype.card ι = 2^k) (hnk : n ≤ k) (hn : 16*r < n)
    (hcover : ∀ S T, P S → Q T →
      (Module.finrank K S : ℝ) ≤ r*Fintype.card ι →
      (Module.finrank K T : ℝ) ≤ r*Fintype.card ι →
      cellMass μ (fun x => projection (M x) S T = 0) ≤ p) :
    cellMass (productLaw (fun _ : ι => μ))
      (fun sample => (Module.finrank K (LinearMap.range (∑ i, M (sample i))) : ℝ) < (2^(k-n) : ℝ)/4) ≤
      (4 : ℝ)^Fintype.card ι*p^(2^(k-n))

end Lax342547.NoCoverRank
end

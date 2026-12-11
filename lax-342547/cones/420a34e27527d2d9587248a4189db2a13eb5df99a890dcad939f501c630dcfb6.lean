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

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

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

open Lax342547.MomentSpace

open scoped BigOperators

def affineValue {I J : Type} [Fintype I] [Fintype J]
    (c : Binary) (a : I → Binary) (b : J → Binary) (x : I → Binary) (y : J → Binary) : Binary :=
    c+dotProduct a x+dotProduct b y

def liftCoordinates {T I : Type} [Fintype T] [DecidableEq I]
    (r : T → I) (x : T → Binary) : I → Binary := ∑ t,x t • Pi.single (r t) 1

def HasProducts {I J : Type} [Fintype I] [Fintype J]
    (s : ℕ) (F : (I → Binary) → (J → Binary) → Binary) : Prop :=
    ∃ c d : Fin s → Binary,∃ a u : Fin s → I → Binary,∃ b v : Fin s → J → Binary,
      ∀ x y,F x y = ∑ p,affineValue (c p) (a p) (b p) x y*affineValue (d p) (u p) (v p) x y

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

abbrev Points (m : ℕ) := Fin m → Binary

abbrev Tests (T : Type) (s m : ℕ) :=
  (Points m × Points m) ⊕ (T × (Fin (2*s+1) → Fin m) × (Fin (2*s+1) → Fin m))

def testCondition {T : Type} [Fintype T] (s m : ℕ)
    (F : T → Points m → Points m → Binary) : Tests T s m → Prop
  | Sum.inl (x,y) => (∑ l,F l x y) = dotProduct x y
  | Sum.inr (l,r,c) => Function.Injective r → Function.Injective c →
      HasProducts s (fun x y => F l (liftCoordinates r x) (liftCoordinates c y))

axiom prediction_error_budget {T Ω : Type} [Fintype T] [Fintype Ω]
    (s m : ℕ) (hm : 2*s*Fintype.card T < m)
    (μ : Ω → ℝ) (hμ : Probability μ)
    (pred : Ω → T → Points m → Points m → Binary)
    (A : Tests T s m → Type) [∀ j,Fintype (A j)]
    (ρ σ F : ∀ j,A j → ℝ) (hσ : ∀ j,Probability (σ j))
    (L ε η : Tests T s m → ℝ) (hL : ∀ j,0 ≤ L j)
    (hcap : ∀ j o,σ j o ≤ L j*ρ j o)
    (hvar : ∀ j,(∑ o,ρ j o*(F j o-eventMean μ (fun ω => testCondition s m (pred ω) j))^2) ≤ ε j)
    (hsuccess : ∀ j,1-η j ≤ ∑ o,σ j o*F j o) :
    1 ≤ ∑ j : Tests T s m,(η j+Real.sqrt (L j*ε j))

end

end Lax342547.SyntheticRankTransfer
end

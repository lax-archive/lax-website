-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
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

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.SmallSliceRank
section
namespace Lax342547.SmallSliceRank

open Lax342547.MomentSpace

open scoped BigOperators

def crossCoefficients {I J : Type} [DecidableEq I] [DecidableEq J]
    (F : (I → Binary) → (J → Binary) → Binary) : Matrix I J Binary :=
    fun i j => F (Pi.single i 1) (Pi.single j 1)+F (Pi.single i 1) 0+
      F 0 (Pi.single j 1)+F 0 0

def affineValue {I J : Type} [Fintype I] [Fintype J]
    (c : Binary) (a : I → Binary) (b : J → Binary) (x : I → Binary) (y : J → Binary) : Binary :=
    c+dotProduct a x+dotProduct b y

def liftCoordinates {T I : Type} [Fintype T] [DecidableEq I]
    (r : T → I) (x : T → Binary) : I → Binary := ∑ t,x t • Pi.single (r t) 1

def HasProducts {I J : Type} [Fintype I] [Fintype J]
    (s : ℕ) (F : (I → Binary) → (J → Binary) → Binary) : Prop :=
    ∃ c d : Fin s → Binary,∃ a u : Fin s → I → Binary,∃ b v : Fin s → J → Binary,
      ∀ x y,F x y = ∑ p,affineValue (c p) (a p) (b p) x y*affineValue (d p) (u p) (v p) x y

axiom rank_from_local_products {I J : Type} [Fintype I] [Fintype J]
    [DecidableEq I] [DecidableEq J] (s : ℕ) (F : (I → Binary) → (J → Binary) → Binary)
    (h : ∀ r : Fin (2*s+1) → I,∀ c : Fin (2*s+1) → J,
      Function.Injective r → Function.Injective c →
      HasProducts s (fun x y => F (liftCoordinates r x) (liftCoordinates c y))) :
    (crossCoefficients F).rank ≤ 2*s

end Lax342547.SmallSliceRank
end

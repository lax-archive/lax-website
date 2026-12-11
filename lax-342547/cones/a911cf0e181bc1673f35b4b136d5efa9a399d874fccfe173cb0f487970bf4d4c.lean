-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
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
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace
end Lax342547.MomentSpace
end

-- Lax342547.RealCellLaws
section
namespace Lax342547.RealCellLaws
end Lax342547.RealCellLaws
end

-- Lax342547.RawFrames
section
namespace Lax342547.RawFrames
end Lax342547.RawFrames
end

-- Lax342547.FrameTuples
section
namespace Lax342547.FrameTuples
end Lax342547.FrameTuples
end

-- Lax342547.CrossBatchMixing
section
namespace Lax342547.CrossBatchMixing
end Lax342547.CrossBatchMixing
end

-- Lax342547.CrossGramBasis
section
namespace Lax342547.CrossGramBasis

open Lax342547.MomentSpace Lax342547.CrossBatchMixing

open scoped BigOperators

variable {I J K L : Type} [Fintype I] [Fintype J] [Fintype K] [Fintype L]
  [DecidableEq I] [DecidableEq J] [DecidableEq K] [DecidableEq L]

abbrev Slots (I J K L : Type) := (I × L) ⊕ (J × K)

end Lax342547.CrossGramBasis
end

-- Lax342547.GramOrbitDensity
section
namespace Lax342547.GramOrbitDensity
end Lax342547.GramOrbitDensity
end

-- Lax342547.RawFrameComparison
section
namespace Lax342547.RawFrameComparison

noncomputable section

open Lax342547.MomentSpace Lax342547.FrameTuples Lax342547.RealCellLaws

open Lax342547.GramOrbitDensity Lax342547.RawFrames

open scoped BigOperators

def errorBound (n : ℕ) (I J K L : Type) [Fintype I] [Fintype J] [Fintype K] [Fintype L] : ℝ :=
  (2 : ℝ)^(Fintype.card (Lax342547.CrossGramBasis.Slots I J K L)+2)*
    ((((2 : ℝ)^(Fintype.card I*Fintype.card J+2))*
      ((2 : ℝ)^(Fintype.card K*Fintype.card L+2))/Real.sqrt ((2 : ℝ)^n))+
      (((2 : ℝ)^(Fintype.card I*Fintype.card J+2))*
        ((2 : ℝ)^(Fintype.card K*Fintype.card L+2))*
        (((2 : ℝ)^(Fintype.card I+Fintype.card K)+(2 : ℝ)^(Fintype.card J+Fintype.card L))/(2 : ℝ)^n)))

def scale (I J K L : Type) [Fintype I] [Fintype J] [Fintype K] [Fintype L] : ℝ :=
  (2 : ℝ)^(Fintype.card (Lax342547.CrossGramBasis.Slots I J K L)+2)*
    ((2 : ℝ)^(Fintype.card I*Fintype.card J+2))*
    ((2 : ℝ)^(Fintype.card K*Fintype.card L+2))*
    (1+((2 : ℝ)^(Fintype.card I+Fintype.card K)+(2 : ℝ)^(Fintype.card J+Fintype.card L)))

variable {I J K L : Type} [Fintype I] [Fintype J] [Fintype K] [Fintype L]

variable {B H : Type} [Fintype B] [Fintype H]

end

end Lax342547.RawFrameComparison
end

-- Lax342547.AffineSliceScales
section
namespace Lax342547.AffineSliceScales

noncomputable section

open Lax342547.RawFrameComparison

def budget (S D : Type) [Fintype S] [Fintype D] (N n : ℕ) (β : ℝ) : ℝ :=
    (Fintype.card S : ℝ)*errorBound N (Option D) (Option D) (Option D) (Option D)+
      4*(((2 : ℝ)^(2*Fintype.card D+1)/(2 : ℝ)^n)/β^2)

def scale (S D : Type) [Fintype S] [Fintype D] (β : ℝ) : ℝ :=
    (Fintype.card S : ℝ)*Lax342547.RawFrameComparison.scale (Option D) (Option D) (Option D) (Option D)+
      4*((2 : ℝ)^(2*Fintype.card D+1)/β^2)

axiom budget_decay (S D : Type) [Fintype S] [Fintype D] (N n : ℕ) (β : ℝ) (hn : n ≤ N) :
    budget S D N n β ≤ scale S D β/(2 : ℝ)^(n/2)

end

end Lax342547.AffineSliceScales
end

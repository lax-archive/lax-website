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
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.DFinsupp
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace
end Lax342547.MomentSpace
end

-- Lax342547.GreedySpaces
section
namespace Lax342547.GreedySpaces

open Lax342547.MomentSpace

open scoped BigOperators

axiom accumulated_dimension {K V Ω : Type} [Field K] [AddCommGroup V] [Module K V]
    [FiniteDimensional K V] (U : Ω → Submodule K V) (r n : ℕ) (s : Fin n → Ω)
    (hU : ∀ x,Module.finrank K (U x) ≤ r) :
    Module.finrank K ↥(⨆ i : Fin n,U (s i)) ≤ r*n

end Lax342547.GreedySpaces
end

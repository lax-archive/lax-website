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

-- Lax342547.InjectionBudgets
section
namespace Lax342547.InjectionBudgets

axiom amplified_ratio_budget (h K ℓ t m c N : ℕ) (L gap count : ℝ)
    (hL : 0 ≤ L) (hg : 1/(2 : ℝ)^t ≤ gap)
    (hLc : L ≤ (2 : ℝ)^m) (hc : count ≤ (2 : ℝ)^c) (hcount : 0 ≤ count)
    (hb : m+c+h*K+(2*K+t)*ℓ+N ≤ h*ℓ) :
    count*((L*((2 : ℝ)^(h*K+2*K*ℓ)/(2 : ℝ)^(h*ℓ)))/gap^ℓ) ≤ 1/(2 : ℝ)^N

end Lax342547.InjectionBudgets
end

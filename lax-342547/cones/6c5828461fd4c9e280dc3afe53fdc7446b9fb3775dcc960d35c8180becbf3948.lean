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
import Mathlib.Data.Nat.Log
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

-- Lax342547.DyadicMoments
section
namespace Lax342547.DyadicMoments

axiom dyadic_budget_with_fixed_parameters (c n a Γ P h N : ℕ) (hc : 0 < c)
    (hN : c*2^(n+2) ≤ N) (hP : 2^n*(2+a+Γ*(2*c)+1) ≤ P)
    (hh : 4*2^n*(a+Γ*(2*c)+1) ≤ h) :
    ∃ k t : ℕ, n+2 ≤ k ∧ 2*t = 2^k ∧ c*2^k ≤ N ∧
      (((4 : ℝ)^(2*t)*(1/(2 : ℝ)^P)^(2^(k-n))+
        1/(2 : ℝ)^(h*2^(k-(n+2))))/(1/(2 : ℝ)^a)^(2*t)) ≤
          1/(2 : ℝ)^(Γ*N)

end Lax342547.DyadicMoments
end

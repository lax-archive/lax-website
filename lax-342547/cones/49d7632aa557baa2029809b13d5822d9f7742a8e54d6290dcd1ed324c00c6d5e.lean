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
import Mathlib.Data.Matrix.Basis
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.SelectorInterpolation
section
namespace Lax342547.SelectorInterpolation

open Lax342547.MomentSpace

def monomial {b : ℕ} (S : Finset (Fin b)) : (Fin b → Binary) → Binary :=
  fun s => ∏ i ∈ S, s i

def selectorSpan (b degree : ℕ) : Submodule Binary ((Fin b → Binary) → Binary) :=
  Submodule.span Binary {f | ∃ S : Finset (Fin b), S.card ≤ degree ∧ f = monomial S}

end Lax342547.SelectorInterpolation
end

-- Lax342547.PolynomialTensors
section
namespace Lax342547.PolynomialTensors

open Lax342547.MomentSpace Lax342547.SelectorInterpolation

open scoped BigOperators

axiom linear_outer_product_degree_bound {b d : ℕ} {I : Type} [Fintype I]
    (φ : Module.Dual Binary (Matrix I I Binary)) (z : I → (Fin b → Binary) → Binary)
    (hz : ∀ i, z i ∈ selectorSpan b d) :
    (fun x => φ (Matrix.of (fun i j => z i x*z j x))) ∈ selectorSpan b (d+d)

end Lax342547.PolynomialTensors
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.FreeModule.Finite.Matrix
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.SetTheory.Cardinal.Finite

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace
end Lax342547.MomentSpace
end

-- Lax342547.MetadataPins
section
namespace Lax342547.MetadataPins
end Lax342547.MetadataPins
end

-- Lax342547.SplitTrimming
section
namespace Lax342547.SplitTrimming

open Lax342547.MomentSpace Lax342547.MetadataPins

open scoped ENNReal

axiom small_fibers {Ω K : Type} [Fintype K] (p : PMF Ω) (f : Ω → K) (τ : ℝ≥0∞) :
    p.toOuterMeasure {o | p.toOuterMeasure {x | f x = f o} < τ} ≤ Fintype.card K * τ

end Lax342547.SplitTrimming
end

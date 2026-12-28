-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Basic
import Mathlib.Probability.ProbabilityMassFunction.Constructions

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace
end Lax342547.MomentSpace
end

-- Lax342547.RawFrames
section
namespace Lax342547.RawFrames
end Lax342547.RawFrames
end

-- Lax342547.FrameSymmetry
section
namespace Lax342547.FrameSymmetry
end Lax342547.FrameSymmetry
end

-- Lax342547.ProductImages
section
namespace Lax342547.ProductImages
end Lax342547.ProductImages
end

-- Lax342547.TensorIntersections
section
namespace Lax342547.TensorIntersections
end Lax342547.TensorIntersections
end

-- Lax342547.RawIntersections
section
namespace Lax342547.RawIntersections

open Lax342547.MomentSpace Lax342547.RawFrames Lax342547.FrameSymmetry

open Lax342547.ProductImages Lax342547.TensorIntersections

open scoped ENNReal

variable {Comp B H N : Type} [Fintype Comp] [Fintype B] [Fintype H] [Fintype N]

axiom exists_paper_intersection_scale (pStar g h c : ℕ) :
    ∃ M : ℕ, ∀ n : ℕ, 1 ≤ n →
      2 * (pStar * (1 + (g * g + 3) * n) + h) + 1 ≤ M * n ∧
      (4 : ℝ) * (pStar * (1 + (g * g + 3) * n) + h : ℕ) ≤ (1 / 4 : ℝ) * (M * n : ℕ) ∧
      (8 : ℝ) * c ≤ (1 / 4 : ℝ) * (M * n : ℕ) ∧
      ∀ D : ℕ, (c * (2 * (pStar * (1 + (g * g + 3) * n) + h)) * (2 * D) : ℕ) ≤
        (D : ℝ) * (M * n : ℕ) / 4

end Lax342547.RawIntersections
end

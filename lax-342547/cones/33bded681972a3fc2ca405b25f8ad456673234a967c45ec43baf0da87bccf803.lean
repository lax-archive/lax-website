-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
import Mathlib.Algebra.Module.ZMod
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
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.LinearAlgebra.Dimension.Free
import Mathlib.LinearAlgebra.Dimension.LinearMap
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Finsupp.LSum
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Bilinear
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

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages
end Lax342547.RetainedImages
end

-- Lax342547.CollisionPruning
section
namespace Lax342547.CollisionPruning
end Lax342547.CollisionPruning
end

-- Lax342547.KeyMeasures
section
namespace Lax342547.KeyMeasures

noncomputable def keyMass {Ω Q : Type} [Fintype Ω]
    (ρ : Ω → ℝ) (key : Ω → Q) (accepted : Ω → Prop) (q : Q) : ℝ := by
  classical
  exact ∑ ω, if accepted ω ∧ key ω = q then ρ ω else 0

end Lax342547.KeyMeasures
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging
end Lax342547.CellAveraging
end

-- Lax342547.ParameterCellAveraging
section
namespace Lax342547.ParameterCellAveraging
end Lax342547.ParameterCellAveraging
end

-- Lax342547.RecordCollision
section
namespace Lax342547.RecordCollision
end Lax342547.RecordCollision
end

-- Lax342547.FiniteCollision
section
namespace Lax342547.FiniteCollision

open Lax342547.RecordCollision Lax342547.KeyMeasures Lax342547.CellAveraging

open Lax342547.RetainedImages Lax342547.ParameterCellAveraging Lax342547.CollisionPruning

noncomputable def acceptedDensity {A Ω Q : Type} [Fintype A] [Fintype Ω]
    (p : A → ℝ) (ρ : Ω → ℝ) (key : A → Ω → Q) (accept : A → Ω → Prop) : Q → ℝ :=
  fun q => ∑ x, p x * keyMass ρ (key x) (accept x) q

end Lax342547.FiniteCollision
end

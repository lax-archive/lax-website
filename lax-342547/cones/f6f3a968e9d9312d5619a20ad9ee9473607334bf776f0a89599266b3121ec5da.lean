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
import Mathlib.LinearAlgebra.Quotient.Defs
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

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.FrozenRecords
section
namespace Lax342547.FrozenRecords

open Lax342547.MomentSpace Lax342547.ConcreteGeometry

noncomputable def record {I X N : Type} [Fintype N]
    (A : (I → Binary) →ₗ[Binary] (N → Binary)) (frozen : X → N → Binary) : Matrix I X Binary := by
  classical
  exact fun i x => dotProduct (A (Pi.single i 1)) (frozen x)

axiom two_records_cross_agreement {I J X Y N : Type}
    [Fintype I] [Fintype J] [Fintype N]
    (A A' : (I → Binary) →ₗ[Binary] (N → Binary))
    (B B' : (J → Binary) →ₗ[Binary] (N → Binary))
    (left : X → I → Binary) (right : Y → J → Binary)
    (leftImages : X → N → Binary) (rightImages : Y → N → Binary)
    (hleft : ∀ x, A (left x) = leftImages x ∧ A' (left x) = leftImages x)
    (hright : ∀ y, B (right y) = rightImages y ∧ B' (right y) = rightImages y)
    (hrecA : record A rightImages = record A' rightImages)
    (hrecB : record B leftImages = record B' leftImages) :
    (∀ v ∈ Submodule.span Binary (Set.range left), ∀ w,
      dotProduct (A v) (B w) = dotProduct (A' v) (B' w)) ∧
    (∀ v w, w ∈ Submodule.span Binary (Set.range right) →
      dotProduct (A v) (B w) = dotProduct (A' v) (B' w))

end Lax342547.FrozenRecords
end

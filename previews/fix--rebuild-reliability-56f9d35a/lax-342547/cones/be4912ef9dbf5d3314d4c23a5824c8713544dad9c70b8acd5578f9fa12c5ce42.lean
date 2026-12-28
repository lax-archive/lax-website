-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Sqrt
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

-- Lax342547.CollisionPruning
section
namespace Lax342547.CollisionPruning

noncomputable def retained {C : Type} [Fintype C] (a : C → ℝ) (τ : ℝ) : ℝ :=
  ∑ c, if τ ≤ a c then a c else 0

axiom averaged_pruning {A B Q C D : Type} [Fintype A] [Fintype B]
    [Fintype Q] [Fintype C] [Fintype D]
    (pA : A → ℝ) (pB : B → ℝ)
    (a : A → B → Q → C → ℝ) (b : B → A → Q → D → ℝ) (τ : ℝ)
    (hτ : 0 ≤ τ) (hpA : ∀ x, 0 ≤ pA x) (hpB : ∀ y, 0 ≤ pB y)
    (hsA : ∑ x, pA x = 1) (hsB : ∑ y, pB y = 1)
    (ha : ∀ x y q c, 0 ≤ a x y q c) (hb : ∀ y x q d, 0 ≤ b y x q d)
    (haSum : ∀ x y, (∑ q, ∑ c, a x y q c) ≤ 1)
    (hbSum : ∀ y x, (∑ q, ∑ d, b y x q d) ≤ 1) :
    (∑ x, ∑ y, pA x * pB y *
      ((∑ q, (∑ c, a x y q c) * (∑ d, b y x q d)) -
        (∑ q, retained (a x y q) τ * retained (b y x q) τ))) ≤
      (Fintype.card C + Fintype.card D : ℝ) * τ

end Lax342547.CollisionPruning
end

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

-- Lax342547.PushforwardWalsh
section
namespace Lax342547.PushforwardWalsh
end Lax342547.PushforwardWalsh
end

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages
end Lax342547.RetainedImages
end

-- Lax342547.RealCellLaws
section
namespace Lax342547.RealCellLaws

open Lax342547.RetainedImages Lax342547.PushforwardWalsh

open scoped ENNReal

noncomputable def weights {Ω : Type} (p : PMF Ω) : Ω → ℝ := fun ω => (p ω).toReal

end Lax342547.RealCellLaws
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging
end Lax342547.CellAveraging
end

-- Lax342547.PairRecovery
section
namespace Lax342547.PairRecovery

open Lax342547.RealCellLaws

open scoped ENNReal

noncomputable def pairMass {ΩA ΩB : Type} [Fintype ΩA] [Fintype ΩB]
    (α : ΩA → ℝ) (β : ΩB → ℝ) (H : ΩA → ΩB → Prop) : ℝ := by
  classical
  exact ∑ a, ∑ b, if H a b then α a * β b else 0

noncomputable def independentPair {ΩA ΩB : Type} (p : PMF ΩA) (q : PMF ΩB) : PMF (ΩA × ΩB) :=
  p.bind (fun a => q.map (fun b => (a,b)))

end Lax342547.PairRecovery
end

-- Lax342547.ParameterCellAveraging
section
namespace Lax342547.ParameterCellAveraging

open Lax342547.CellAveraging Lax342547.RetainedImages

noncomputable def average {A B : Type} [Fintype A] [Fintype B]
    (p : A → ℝ) (q : B → ℝ) (f : A → B → ℝ) : ℝ := ∑ x, ∑ y, p x * q y * f x y

end Lax342547.ParameterCellAveraging
end

-- Lax342547.LeafCollision
section
namespace Lax342547.LeafCollision

open Lax342547.RealCellLaws Lax342547.PairRecovery Lax342547.ParameterCellAveraging

open scoped ENNReal

axiom original_law_exponential_collision {Ω J : Type} [Fintype Ω] [Fintype J]
    (σ : PMF Ω) (S : Set Ω) (hS : ∃ o ∈ S, o ∈ σ.support)
    (p : J → PMF Ω) (w : J → ℝ≥0∞) (hw : ∀ j, w j ≠ ⊤)
    (hwsum : ∑ j, (w j).toReal = 1)
    (hp : ∀ a, (σ.filter S hS) a = ∑ j, w j * p j a)
    (H : Ω → Ω → Prop) (overlap : J → J → ℝ) (k η N keys error agreement : ℝ)
    (hkeys : 0 < keys) (hkeybound : keys ≤ (2:ℝ)^(k*N))
    (hoverlap : (2:ℝ)^(-η*N) ≤ average (fun j => (w j).toReal) (fun j => (w j).toReal) overlap)
    (herror : error ≤ (2:ℝ)^(-N/200)) (hscale : 1 ≤ (1/200-η)*N)
    (hagreement : (2:ℝ)^(-N/50) ≤ agreement)
    (hmass : (2:ℝ)^(-η*N) ≤ (σ.toOuterMeasure S).toReal)
    (hbound : ∀ j l, agreement*(overlap j l-error)/keys ≤ pairMass (weights (p j)) (weights (p l)) H) :
    (2:ℝ)^(-((k+1/50+3*η)*N)-1) ≤
      ((independentPair σ σ).toOuterMeasure {ab | H ab.1 ab.2}).toReal

end Lax342547.LeafCollision
end

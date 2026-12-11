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

-- Lax342547.Walsh
section
namespace Lax342547.Walsh
end Lax342547.Walsh
end

-- Lax342547.PushforwardWalsh
section
namespace Lax342547.PushforwardWalsh

open Lax342547.MomentSpace Lax342547.Walsh

noncomputable def push {Ω X : Type} [Fintype Ω] (ρ : Ω → ℝ) (image : Ω → X) (x : X) : ℝ := by
  classical
  exact ∑ ω, if image ω = x then ρ ω else 0

end Lax342547.PushforwardWalsh
end

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages
end Lax342547.RetainedImages
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.ExactPins
section
namespace Lax342547.ExactPins
end Lax342547.ExactPins
end

-- Lax342547.CoefficientPhase
section
namespace Lax342547.CoefficientPhase

open Lax342547.MomentSpace Lax342547.Walsh

noncomputable def factorImage {I R N : Type} [Fintype I]
    (A : Matrix I R Binary) (X : Matrix N I Binary) : R × N → Binary :=
  fun rn => (X * A) rn.2 rn.1

end Lax342547.CoefficientPhase
end

-- Lax342547.RetainedCharacters
section
namespace Lax342547.RetainedCharacters
end Lax342547.RetainedCharacters
end

-- Lax342547.ComponentCharacters
section
namespace Lax342547.ComponentCharacters

open Lax342547.ConcreteGeometry

open Lax342547.MomentSpace Lax342547.Walsh Lax342547.CoefficientPhase

open Lax342547.PushforwardWalsh Lax342547.RetainedCharacters

noncomputable def blockImage {Axis N : Type} {I R : Axis → Type}
    [Fintype N] [∀ a, Fintype (I a)]
    (A : ∀ a, Matrix (I a) (R a) Binary) (X : ∀ a, Matrix N (I a) Binary) :
    ((Σ a, R a) × N) → Binary := fun v => factorImage (A v.1.1) (X v.1.1) (v.1.2,v.2)

end Lax342547.ComponentCharacters
end

-- Lax342547.RealCellLaws
section
namespace Lax342547.RealCellLaws
end Lax342547.RealCellLaws
end

-- Lax342547.LeafCellImages
section
namespace Lax342547.LeafCellImages

open Lax342547.MomentSpace Lax342547.ExactPins

open Lax342547.RealCellLaws Lax342547.RetainedImages Lax342547.PushforwardWalsh

open scoped ENNReal

noncomputable def freshImage {Ω Axis I N : Type} {V : Axis → Type}
    [∀ a, AddCommGroup (V a)] [∀ a, Module Binary (V a)]
    (A : Ω → Axis → (I → Binary) →ₗ[Binary] (N → Binary))
    (fresh : ∀ a, V a →ₗ[Binary] (I → Binary))
    (ω : Ω) : ∀ a, V a →ₗ[Binary] (N → Binary) := fun a => (A ω a).comp (fresh a)

end Lax342547.LeafCellImages
end

-- Lax342547.LeafBlockCaps
section
namespace Lax342547.LeafBlockCaps

open Lax342547.MomentSpace Lax342547.ExactPins Lax342547.PushforwardWalsh

open Lax342547.RealCellLaws Lax342547.LeafCellImages Lax342547.ComponentCharacters

open Lax342547.CoefficientPhase

open scoped ENNReal

noncomputable def decodedImages {Axis N : Type} {R : Axis → Type} [∀ _a, Fintype (R _a)]
    (y : ((Σ a, R a) × N) → Binary) : ∀ a, (R a → Binary) →ₗ[Binary] (N → Binary) :=
  fun a => Matrix.mulVecLin (fun n i => y (⟨a,i⟩,n))

axiom block_image_push {Ω Axis I N : Type} {R : Axis → Type}
    [Fintype Ω] [Fintype I] [Fintype N] [∀ _a, Fintype (R _a)]
    (ρ : Ω → ℝ) (F : ∀ a, Matrix I (R a) Binary) (X : Ω → ∀ _a, Matrix N I Binary)
    (y : ((Σ a, R a) × N) → Binary) : by
      classical
      exact push ρ (fun ω => blockImage F (X ω)) y =
        push ρ (freshImage (fun ω a => (X ω a).mulVecLin) (fun a => (F a).mulVecLin))
          (decodedImages y)

end Lax342547.LeafBlockCaps
end

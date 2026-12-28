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

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

def SelectorCoordinates (b degree : ℕ) :=
  {S : Finset (Fin b) // S.card ≤ degree}

instance (b degree : ℕ) : Fintype (SelectorCoordinates b degree) :=
  inferInstanceAs (Fintype {S : Finset (Fin b) // S.card ≤ degree})

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.CutProfiles
section
namespace Lax342547.CutProfiles
end Lax342547.CutProfiles
end

-- Lax342547.TagGeometry
section
namespace Lax342547.TagGeometry

open Lax342547.MomentSpace

abbrev Tag (k : ℕ) := ZMod (2 * k + 1)

abbrev Base (k n : ℕ) := ((Tag k × Tag k) × Fin n) ⊕ (Fin 3 × Fin n)

end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry

open Lax342547.MomentSpace Lax342547.TagGeometry

abbrev Coordinate (k n b degree : ℕ) := SelectorCoordinates b degree × Option (Base k n)

abbrev Vector (k n b degree : ℕ) := Coordinate k n b degree → Binary

end Lax342547.ConcreteGeometry
end

-- Lax342547.ConcreteCut
section
namespace Lax342547.ConcreteCut
end Lax342547.ConcreteCut
end

-- Lax342547.ExactPins
section
namespace Lax342547.ExactPins
end Lax342547.ExactPins
end

-- Lax342547.ProjectedPins
section
namespace Lax342547.ProjectedPins
end Lax342547.ProjectedPins
end

-- Lax342547.TableSpaces
section
namespace Lax342547.TableSpaces
end Lax342547.TableSpaces
end

-- Lax342547.PairedWitnesses
section
namespace Lax342547.PairedWitnesses
end Lax342547.PairedWitnesses
end

-- Lax342547.BarredSpaces
section
namespace Lax342547.BarredSpaces
end Lax342547.BarredSpaces
end

-- Lax342547.ResponseMatrices
section
namespace Lax342547.ResponseMatrices
end Lax342547.ResponseMatrices
end

-- Lax342547.BaseCompression
section
namespace Lax342547.BaseCompression

open Lax342547.MomentSpace

open Lax342547.TagGeometry Lax342547.ConcreteGeometry Lax342547.ConcreteCut Lax342547.CutProfiles

def liftBase {Coord Base : Type}
    (f : (Base → Binary) →ₗ[Binary] (Base → Binary)) :
    (Coord × Option Base → Binary) →ₗ[Binary] (Coord × Option Base → Binary) where
  toFun v c := match c.2 with
    | none => v (c.1, none)
    | some b => f (fun b => v (c.1, some b)) b
  map_add' v w := by
    ext ⟨a, c⟩
    cases c with
    | none => rfl
    | some b => exact congrFun (f.map_add _ _) b
  map_smul' c v := by
    ext ⟨a, q⟩
    cases q with
    | none => rfl
    | some b => exact congrFun (f.map_smul c _) b

abbrev Block (k : ℕ) := (Tag k × Tag k) ⊕ Fin 3

def blockMap {k n : ℕ} (A : Block k → (Fin n → Binary) →ₗ[Binary] (Fin n → Binary)) :
    (Base k n → Binary) →ₗ[Binary] (Base k n → Binary) where
  toFun z q := match q with
    | Sum.inl ((d, t), i) => A (Sum.inl (d, t)) (fun j => z (Sum.inl ((d, t), j))) i
    | Sum.inr (q, i) => A (Sum.inr q) (fun j => z (Sum.inr (q, j))) i
  map_add' z w := by
    ext q
    rcases q with ⟨⟨d, t⟩, i⟩ | ⟨q, i⟩ <;> exact congrFun (LinearMap.map_add _ _ _) i
  map_smul' c z := by
    ext q
    rcases q with ⟨⟨d, t⟩, i⟩ | ⟨q, i⟩ <;> exact congrFun (LinearMap.map_smul _ c _) i

end Lax342547.BaseCompression
end

-- Lax342547.ConstrainedCompression
section
namespace Lax342547.ConstrainedCompression

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.ConcreteGeometry

open Lax342547.BaseCompression

open Lax342547.PairedWitnesses Lax342547.TableSpaces Lax342547.ProjectedPins

open Lax342547.ConcreteCut Lax342547.ResponseMatrices

open Lax342547.CutProfiles Lax342547.ExactPins Lax342547.BarredSpaces

axiom exists_block_compression {I X : Type} [Fintype I] [AddCommGroup X] [Module Binary X]
    [FiniteDimensional Binary X] {k n b degree B R : ℕ}
    (S : I → Submodule Binary (Vector k n b degree))
    (hS : ∀ i, Module.finrank Binary (S i) ≤ B)
    (T : I → Vector k n b degree →ₗ[Binary] X)
    (hT : ∀ i, Module.finrank Binary (LinearMap.range (T i)) ≤ R) :
    ∃ A : Block k → (Fin n → Binary) →ₗ[Binary] (Fin n → Binary),
      (∀ q, Module.finrank Binary (LinearMap.range (A q)) ≤
        Fintype.card I * Fintype.card (SelectorCoordinates b degree) * (B + R)) ∧
      (∀ i v, v ∈ S i → liftBase (blockMap A) v = v) ∧
      ∀ i, (T i).comp (liftBase (blockMap A)) = T i

end Lax342547.ConstrainedCompression
end

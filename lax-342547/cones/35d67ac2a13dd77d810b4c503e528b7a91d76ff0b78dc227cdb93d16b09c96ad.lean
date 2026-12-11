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

-- Lax342547.HoleRelation
section
namespace Lax342547.HoleRelation
end Lax342547.HoleRelation
end

-- Lax342547.CutProfiles
section
namespace Lax342547.CutProfiles
end Lax342547.CutProfiles
end

-- Lax342547.TagGeometry
section
namespace Lax342547.TagGeometry
end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.RawFrames
section
namespace Lax342547.RawFrames
end Lax342547.RawFrames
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

open Lax342547.MomentSpace Lax342547.ExactPins Lax342547.ProjectedPins

def primalEmbedding {B H : Type} (i : Fin 2) :
    (B → Binary) →ₗ[Binary] ((Fin 2 × (B ⊕ H)) → Binary) where
  toFun v x := if x.1 = i then Sum.elim v (fun _ => 0) x.2 else 0
  map_add' v w := by ext ⟨j, b | h⟩ <;> by_cases hj : j = i <;> simp [hj]
  map_smul' c v := by ext ⟨j, b | h⟩ <;> by_cases hj : j = i <;> simp [hj]

def channelEmbedding {B H : Type} (i : Fin 2) :
    (H → Binary) →ₗ[Binary] ((Fin 2 × (B ⊕ H)) → Binary) where
  toFun v x := if x.1 = i then Sum.elim (fun _ => 0) v x.2 else 0
  map_add' v w := by ext ⟨j, b | h⟩ <;> by_cases hj : j = i <;> simp [hj]
  map_smul' c v := by ext ⟨j, b | h⟩ <;> by_cases hj : j = i <;> simp [hj]

end Lax342547.TableSpaces
end

-- Lax342547.ProductImages
section
namespace Lax342547.ProductImages
end Lax342547.ProductImages
end

-- Lax342547.ReferencePins
section
namespace Lax342547.ReferencePins
end Lax342547.ReferencePins
end

-- Lax342547.TableContractions
section
namespace Lax342547.TableContractions
end Lax342547.TableContractions
end

-- Lax342547.RawContractions
section
namespace Lax342547.RawContractions
end Lax342547.RawContractions
end

-- Lax342547.PairedWitnesses
section
namespace Lax342547.PairedWitnesses
end Lax342547.PairedWitnesses
end

-- Lax342547.CoefficientPhase
section
namespace Lax342547.CoefficientPhase
end Lax342547.CoefficientPhase
end

-- Lax342547.RetainedCharacters
section
namespace Lax342547.RetainedCharacters
end Lax342547.RetainedCharacters
end

-- Lax342547.ComponentTests
section
namespace Lax342547.ComponentTests
end Lax342547.ComponentTests
end

-- Lax342547.PrimalRecords
section
namespace Lax342547.PrimalRecords

open Lax342547.MomentSpace Lax342547.TableContractions Lax342547.ConcreteGeometry

open Lax342547.ConcreteCut Lax342547.TagGeometry Lax342547.CutProfiles

open Lax342547.PairedWitnesses Lax342547.RawContractions Lax342547.RawFrames Lax342547.HoleRelation

abbrev EntryIndex (Comp B H : Type) := Fin 2 × Fin 2 × Comp × Fin 2 × Fin 2 × B × H

end Lax342547.PrimalRecords
end

-- Lax342547.PrimalGramTests
section
namespace Lax342547.PrimalGramTests

open Lax342547.MomentSpace Lax342547.ConcreteGeometry Lax342547.TableSpaces

open Lax342547.TableContractions Lax342547.RawContractions Lax342547.ReferencePins

open Lax342547.ProductImages Lax342547.RetainedCharacters Lax342547.CoefficientPhase

open Lax342547.ComponentTests Lax342547.PrimalRecords Lax342547.RawFrames

noncomputable def entryAxis {Comp B H : Type} (t : EntryIndex Comp B H) : Comp × Bool :=
  (t.2.2.1, decide ((t.1 = 0) ↔ (t.2.1 = 0)))

noncomputable def entryLeft {Comp B H : Type} (t : EntryIndex Comp B H) : (Fin 2 × (B ⊕ H)) → Binary := by
  classical
  exact if t.1 = 0 then primalEmbedding t.2.2.2.1 (Pi.single t.2.2.2.2.2.1 1)
    else channelEmbedding t.2.2.2.2.1 (Pi.single t.2.2.2.2.2.2 1)

noncomputable def entryRight {Comp B H : Type} (t : EntryIndex Comp B H) : (Fin 2 × (B ⊕ H)) → Binary := by
  classical
  exact if t.1 = 0 then channelEmbedding t.2.2.2.2.1 (Pi.single t.2.2.2.2.2.2 1)
    else primalEmbedding t.2.2.2.1 (Pi.single t.2.2.2.2.2.1 1)

noncomputable def entryTests {Comp B H : Type} (t : EntryIndex Comp B H)
    (a : Comp × Bool) : Matrix (Fin 2 × (B ⊕ H)) (Fin 2 × (B ⊕ H)) Binary := by
  classical
  exact if a = entryAxis t then Matrix.vecMulVec (entryLeft t) (entryRight t) else 0

end Lax342547.PrimalGramTests
end

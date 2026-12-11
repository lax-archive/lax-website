-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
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

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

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
end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.ConcreteCut
section
namespace Lax342547.ConcreteCut
end Lax342547.ConcreteCut
end

-- Lax342547.TensorAnnihilators
section
namespace Lax342547.TensorAnnihilators
end Lax342547.TensorAnnihilators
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

-- Lax342547.PairedAnnihilators
section
namespace Lax342547.PairedAnnihilators

open Lax342547.MomentSpace Lax342547.ConcreteGeometry

open Lax342547.ProjectedPins Lax342547.TableSpaces Lax342547.TensorAnnihilators

abbrev Nominal (B H : Type) := (Fin 2 × (B ⊕ H)) → Binary

end Lax342547.PairedAnnihilators
end

-- Lax342547.NominalPrimal
section
namespace Lax342547.NominalPrimal
end Lax342547.NominalPrimal
end

-- Lax342547.SmallTables
section
namespace Lax342547.SmallTables
end Lax342547.SmallTables
end

-- Lax342547.TensorContractions
section
namespace Lax342547.TensorContractions
end Lax342547.TensorContractions
end

-- Lax342547.TableContractions
section
namespace Lax342547.TableContractions
end Lax342547.TableContractions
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

-- Lax342547.PrimalContractions
section
namespace Lax342547.PrimalContractions
end Lax342547.PrimalContractions
end

-- Lax342547.ChannelChanges
section
namespace Lax342547.ChannelChanges

open Lax342547.MomentSpace Lax342547.TableSpaces Lax342547.PairedAnnihilators

open Lax342547.PrimalContractions Lax342547.ExactPins Lax342547.ProjectedPins

open Lax342547.SmallTables Lax342547.TableContractions

open Lax342547.TensorAnnihilators

def perpendicular {H : Type} [Fintype H] (S : Submodule Binary (H → Binary)) :
    Submodule Binary (H → Binary) :=
  LinearMap.BilinForm.orthogonal (dotProductBilin Binary Binary) S

end Lax342547.ChannelChanges
end

-- Lax342547.DerivativeResponses
section
namespace Lax342547.DerivativeResponses
end Lax342547.DerivativeResponses
end

-- Lax342547.ResponseMatrices
section
namespace Lax342547.ResponseMatrices

open Lax342547.MomentSpace Lax342547.ConcreteGeometry

open Lax342547.TensorContractions

open Lax342547.PairedAnnihilators Lax342547.TableSpaces

open Lax342547.ProjectedPins

open Lax342547.TagGeometry Lax342547.ConcreteCut Lax342547.PairedWitnesses Lax342547.CutProfiles

open Lax342547.ExactPins Lax342547.BarredSpaces

open Lax342547.DerivativeResponses Lax342547.ChannelChanges Lax342547.TableContractions

open Lax342547.NominalPrimal Lax342547.TensorAnnihilators

noncomputable def coefficients {B H : Type} [Fintype B] [Fintype H]
    (f g : (B → Binary) →ₗ[Binary] (H → Binary)) : Matrix B B Binary := by
  classical
  exact LinearMap.BilinForm.toMatrix' ((dotProductBilin Binary Binary).compl₁₂ f g)

noncomputable def extraProduct {B H : Type} [Fintype H]
    (D E : Submodule Binary (Nominal B H)) (S T : Submodule Binary (H → Binary))
    (δ : (Nominal B H ⧸ D) →ₗ[Binary] perpendicular S)
    (ε : (Nominal B H ⧸ E) →ₗ[Binary] perpendicular T) :
    (Nominal B H ⧸ D) →ₗ[Binary] (Nominal B H ⧸ E) →ₗ[Binary] Binary :=
  (dotProductBilin Binary Binary).compl₁₂ ((perpendicular S).subtype.comp δ)
    ((perpendicular T).subtype.comp ε)

end Lax342547.ResponseMatrices
end

-- Lax342547.ChannelFactorization
section
namespace Lax342547.ChannelFactorization

open Lax342547.MomentSpace Lax342547.ChannelChanges

open Lax342547.PairedAnnihilators Lax342547.ResponseMatrices

axiom allowed_pure_factor {B H A C E F : Type} [Fintype B] [Fintype H]
    [AddCommGroup A] [Module Binary A] [AddCommGroup C] [Module Binary C]
    [AddCommGroup E] [Module Binary E] [AddCommGroup F] [Module Binary F]
    (D Q : Submodule Binary (Nominal B H)) (S T : Submodule Binary (H → Binary))
    (G : A →ₗ[Binary] (H → Binary)) (dG : C →ₗ[Binary] (H → Binary))
    (G' : E →ₗ[Binary] (H → Binary)) (dG' : F →ₗ[Binary] (H → Binary))
    (β : (Nominal B H ⧸ D) →ₗ[Binary] (Nominal B H ⧸ Q) →ₗ[Binary] Binary) {K R : ℕ}
    (hS : Module.finrank Binary S ≤ K) (hT : Module.finrank Binary T ≤ K)
    (hG : Module.finrank Binary (LinearMap.range G) ≤ R)
    (hdG : Module.finrank Binary (LinearMap.range dG) ≤ R)
    (hG' : Module.finrank Binary (LinearMap.range G') ≤ R)
    (hdG' : Module.finrank Binary (LinearMap.range dG') ≤ R)
    (hcapacity : Module.finrank Binary (LinearMap.range β) + 2 * K + 4 * R ≤ Fintype.card H) :
    ∃ δ : (Nominal B H ⧸ D) →ₗ[Binary] perpendicular S,
    ∃ ε : (Nominal B H ⧸ Q) →ₗ[Binary] perpendicular T,
      extraProduct D Q S T δ ε = β ∧
      (∀ x a, dotProduct (δ x).val (G a) = 0) ∧
      (∀ x c, dotProduct (δ x).val (dG c) = 0) ∧
      (∀ y e, dotProduct (ε y).val (G' e) = 0) ∧
      (∀ y f, dotProduct (ε y).val (dG' f) = 0)

end Lax342547.ChannelFactorization
end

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
end Lax342547.PairedAnnihilators
end

-- Lax342547.SmallTables
section
namespace Lax342547.SmallTables
end Lax342547.SmallTables
end

-- Lax342547.TableContractions
section
namespace Lax342547.TableContractions
end Lax342547.TableContractions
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

-- Lax342547.ResponseMatrices
section
namespace Lax342547.ResponseMatrices
end Lax342547.ResponseMatrices
end

-- Lax342547.ChannelFactorization
section
namespace Lax342547.ChannelFactorization

open Lax342547.MomentSpace Lax342547.ChannelChanges

open Lax342547.PairedAnnihilators Lax342547.ResponseMatrices

noncomputable def remainingValues {A B H : Type} [Fintype H]
    [AddCommGroup A] [Module Binary A] [AddCommGroup B] [Module Binary B]
    (S : Submodule Binary (H → Binary)) (G : A →ₗ[Binary] (H → Binary))
    (D : B →ₗ[Binary] (H → Binary)) : Submodule Binary (H → Binary) :=
  perpendicular (S ⊔ LinearMap.range G ⊔ LinearMap.range D)

axiom remaining_values_factor {X Y A B C D H : Type} [Fintype H]
    [AddCommGroup X] [Module Binary X] [AddCommGroup Y] [Module Binary Y]
    [AddCommGroup A] [Module Binary A] [AddCommGroup B] [Module Binary B]
    [AddCommGroup C] [Module Binary C] [AddCommGroup D] [Module Binary D]
    [FiniteDimensional Binary Y]
    (S T : Submodule Binary (H → Binary))
    (G : A →ₗ[Binary] (H → Binary)) (dG : B →ₗ[Binary] (H → Binary))
    (F : C →ₗ[Binary] (H → Binary)) (dF : D →ₗ[Binary] (H → Binary))
    (β : X →ₗ[Binary] Y →ₗ[Binary] Binary) {K R : ℕ}
    (hS : Module.finrank Binary S ≤ K) (hT : Module.finrank Binary T ≤ K)
    (hG : Module.finrank Binary (LinearMap.range G) ≤ R)
    (hdG : Module.finrank Binary (LinearMap.range dG) ≤ R)
    (hF : Module.finrank Binary (LinearMap.range F) ≤ R)
    (hdF : Module.finrank Binary (LinearMap.range dF) ≤ R)
    (hcapacity : Module.finrank Binary (LinearMap.range β) + 2 * K + 4 * R ≤ Fintype.card H) :
    ∃ f : X →ₗ[Binary] remainingValues S G dG,
    ∃ g : Y →ₗ[Binary] remainingValues T F dF,
      (dotProductBilin Binary Binary).compl₁₂
        ((remainingValues S G dG).subtype.comp f) ((remainingValues T F dF).subtype.comp g) = β

end Lax342547.ChannelFactorization
end

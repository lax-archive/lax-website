-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.BigOperators.Group.List
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.Sort
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Prod
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Logic.Equiv.Set
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.RawFrames
section
namespace Lax342547.RawFrames
end Lax342547.RawFrames
end

-- Lax342547.ChannelDensity
section
namespace Lax342547.ChannelDensity
end Lax342547.ChannelDensity
end

-- Lax342547.Walsh
section
namespace Lax342547.Walsh

open Lax342547.MomentSpace

noncomputable def sign (z : Binary) : ℝ := if z = 0 then 1 else -1

noncomputable def phase {I : Type} [Fintype I] (x y : I → Binary) : ℝ :=
  sign (dotProduct x y)

end Lax342547.Walsh
end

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

-- Lax342547.RelativeEntropy
section
namespace Lax342547.RelativeEntropy
end Lax342547.RelativeEntropy
end

-- Lax342547.RealCellLaws
section
namespace Lax342547.RealCellLaws
end Lax342547.RealCellLaws
end

-- Lax342547.FiniteSampling
section
namespace Lax342547.FiniteSampling
end Lax342547.FiniteSampling
end

-- Lax342547.ChannelCharacters
section
namespace Lax342547.ChannelCharacters

open Lax342547.MomentSpace Lax342547.Walsh Lax342547.RelativeEntropy Lax342547.FiniteSampling

open scoped BigOperators

noncomputable def character {I J : Type} [Fintype I] [Fintype J]
    (A : Matrix I J Binary) (c : (I → Binary) × (J → Binary)) : ℝ := phase c.1 (A.mulVec c.2)

end Lax342547.ChannelCharacters
end

-- Lax342547.TensorCharacters
section
namespace Lax342547.TensorCharacters

open Lax342547.MomentSpace Lax342547.ChannelCharacters Lax342547.FiniteSampling

open scoped BigOperators

noncomputable def tensorCharacter {e I J : Type} [Fintype e] [Fintype I] [Fintype J] (h : ℕ)
    (A : e → Matrix I J Binary) (c : e × Fin h → (I → Binary) × (J → Binary)) : ℝ :=
    ∏ i, character (A i.1) (c i)

end Lax342547.TensorCharacters
end

-- Lax342547.ComponentSpaces
section
namespace Lax342547.ComponentSpaces
end Lax342547.ComponentSpaces
end

-- Lax342547.ComponentDuals
section
namespace Lax342547.ComponentDuals
end Lax342547.ComponentDuals
end

-- Lax342547.CoverProjection
section
namespace Lax342547.CoverProjection
end Lax342547.CoverProjection
end

-- Lax342547.ChannelColumns
section
namespace Lax342547.ChannelColumns

open Lax342547.MomentSpace Lax342547.RawFrames Lax342547.ChannelDensity Lax342547.ChannelCharacters

open Lax342547.RealCellLaws Lax342547.FiniteSampling Lax342547.TensorCharacters

open Lax342547.PushforwardWalsh Lax342547.RetainedImages

open Lax342547.RelativeEntropy Lax342547.ComponentSpaces Lax342547.ComponentDuals Lax342547.CoverProjection

open scoped BigOperators

noncomputable def columnsEquiv {e N : Type} (h : ℕ) :
    (e → Matrix N (Fin h) Binary × Matrix N (Fin h) Binary) ≃
      (e × Fin h → (N → Binary) × (N → Binary)) where
  toFun z := fun a => (fun i => (z a.1).1 i a.2,fun i => (z a.1).2 i a.2)
  invFun c := fun a => (fun i j => (c (a,j)).1 i,fun i j => (c (a,j)).2 i)
  left_inv _ := rfl
  right_inv _ := rfl

end Lax342547.ChannelColumns
end

-- Lax342547.ChannelGroups
section
namespace Lax342547.ChannelGroups

open Lax342547.MomentSpace Lax342547.Walsh Lax342547.TensorCharacters

open Lax342547.ChannelCharacters Lax342547.ChannelColumns

open scoped BigOperators

noncomputable def channelValue {I J : Type} [Fintype I] [Fintype J] (h : ℕ)
    (A : Matrix I J Binary) (X : Matrix I (Fin h) Binary) (Y : Matrix J (Fin h) Binary) : Binary :=
  ∑ k,dotProduct (fun i => X i k) (A.mulVec (fun j => Y j k))

axiom tensor_character_value {e N : Type} [Fintype e] [Fintype N] (h : ℕ)
    (A : e → Matrix N N Binary)
    (z : e → Matrix N (Fin h) Binary × Matrix N (Fin h) Binary) :
    tensorCharacter h A (columnsEquiv h z) = sign (∑ i,channelValue h (A i) (z i).1 (z i).2)

end Lax342547.ChannelGroups
end

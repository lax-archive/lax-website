-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic.DeriveFintype
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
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

-- Lax342547.AffineSliceIndependence
section
namespace Lax342547.AffineSliceIndependence
end Lax342547.AffineSliceIndependence
end

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages
end Lax342547.RetainedImages
end

-- Lax342547.RealCellLaws
section
namespace Lax342547.RealCellLaws
end Lax342547.RealCellLaws
end

-- Lax342547.RawFrames
section
namespace Lax342547.RawFrames
end Lax342547.RawFrames
end

-- Lax342547.FrameTuples
section
namespace Lax342547.FrameTuples
end Lax342547.FrameTuples
end

-- Lax342547.GramOrbitDensity
section
namespace Lax342547.GramOrbitDensity
end Lax342547.GramOrbitDensity
end

-- Lax342547.AffineSliceVariance
section
namespace Lax342547.AffineSliceVariance
end Lax342547.AffineSliceVariance
end

-- Lax342547.Atoms
section
namespace Lax342547.Atoms
end Lax342547.Atoms
end

-- Lax342547.FlavorAffineSlices
section
namespace Lax342547.FlavorAffineSlices
end Lax342547.FlavorAffineSlices
end

-- Lax342547.FixedSelectorGram
section
namespace Lax342547.FixedSelectorGram
end Lax342547.FixedSelectorGram
end

-- Lax342547.PureTesterRoom
section
namespace Lax342547.PureTesterRoom
end Lax342547.PureTesterRoom
end

-- Lax342547.SyntheticGramSlices
section
namespace Lax342547.SyntheticGramSlices

noncomputable section

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.Atoms

open Lax342547.FixedSelectorGram Lax342547.FlavorAffineSlices Lax342547.AffineSliceIndependence

open Lax342547.ConcreteGeometry Lax342547.RetainedImages Lax342547.RealCellLaws

open Lax342547.PureTesterRoom

open Lax342547.AffineSliceVariance Lax342547.RawFrames Lax342547.FrameTuples Lax342547.GramOrbitDensity

open scoped BigOperators ENNReal

set_option backward.isDefEq.respectTransparency false

def sliceGram {q m : ℕ} (R C : Fin q → Fin m) :
    Matrix (Option (Fin q ⊕ Fin q)) (Option (Fin q ⊕ Fin q)) Binary
  | some (Sum.inl i),some (Sum.inr j) => if R i = C j then 1 else 0
  | _,_ => 0

def leftFactor (q : ℕ) (p : Fin q) : Option (Fin q ⊕ Fin q) → Binary
  | some (Sum.inl i) => if p = i then 1 else 0
  | _ => 0

def rightFactor {q m : ℕ} (R C : Fin q → Fin m) (p : Fin q) :
    Option (Fin q ⊕ Fin q) → Binary
  | some (Sum.inr j) => if R p = C j then 1 else 0
  | _ => 0

axiom slice_gram_products {q m : ℕ} (R C : Fin q → Fin m) :
    sliceGram R C = fun i j => ∑ p : Fin q,leftFactor q p i*rightFactor R C p j

end

end Lax342547.SyntheticGramSlices
end

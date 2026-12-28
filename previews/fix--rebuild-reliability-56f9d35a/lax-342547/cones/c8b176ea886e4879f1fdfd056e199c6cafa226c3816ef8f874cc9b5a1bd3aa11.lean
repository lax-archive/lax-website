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

def interval (k : ℕ) (d : Tag k) : Finset (Tag k) :=
  Finset.univ.image (fun i : Fin k => d + (i.val + 1 : ℕ))

abbrev Base (k n : ℕ) := ((Tag k × Tag k) × Fin n) ⊕ (Fin 3 × Fin n)

end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry

open Lax342547.MomentSpace Lax342547.TagGeometry

def ordinary {k n : ℕ} (d t : Tag k) (i : Fin n) : Base k n := Sum.inl ((d, t), i)

def shared {k n : ℕ} (i : Fin n) : Base k n := Sum.inr (0, i)

def pairLeft {n r : ℕ} (h : 2 * r ≤ n) (ρ : Fin r) : Fin n := ⟨2 * ρ.val, by omega⟩

def pairRight {n r : ℕ} (h : 2 * r ≤ n) (ρ : Fin r) : Fin n := ⟨2 * ρ.val + 1, by omega⟩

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

-- Lax342547.ConcreteCut
section
namespace Lax342547.ConcreteCut
end Lax342547.ConcreteCut
end

-- Lax342547.Atoms
section
namespace Lax342547.Atoms

set_option backward.isDefEq.respectTransparency false

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.ConcreteGeometry

open Lax342547.CutProfiles Lax342547.ConcreteCut

inductive Flavor (k : ℕ) where
  | generic
  | sharedOnly
  | pure (blocks : Finset (Tag k × Tag k))
  deriving Fintype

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

noncomputable section

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.ConcreteGeometry

open Lax342547.AffineSliceIndependence Lax342547.FlavorAffineSlices Lax342547.Atoms

open scoped BigOperators ENNReal

set_option backward.isDefEq.respectTransparency false

abbrev TesterBlock (k : ℕ) := Option (Tag k × Tag k)

def testerCoordinate {k n r : ℕ} (hr : 2*r ≤ n)
    (u : TesterBlock k × Fin r × Bool) : Base k n :=
  let i := if u.2.2 then pairRight hr u.2.1 else pairLeft hr u.2.1
  match u.1 with
  | none => shared i
  | some (d,t) => ordinary d t i

def blockRetained {k : ℕ} (l : Tag k) (f : Flavor k) : TesterBlock k → Prop
  | none => match f with | .pure _ => False | _ => True
  | some (d,t) => l ∈ interval k d ∧ match f with
      | .generic => True | .sharedOnly => False | .pure blocks => (d,t) ∈ blocks

end

end Lax342547.FixedSelectorGram
end

-- Lax342547.PureTesterRoom
section
namespace Lax342547.PureTesterRoom

noncomputable section

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.Atoms

open Lax342547.FixedSelectorGram Lax342547.FlavorAffineSlices Lax342547.AffineSliceIndependence

open Lax342547.ConcreteGeometry Lax342547.RetainedImages Lax342547.RealCellLaws

open scoped BigOperators ENNReal

set_option backward.isDefEq.respectTransparency false

def pureOutside {k : ℕ} (T₀ : Finset (Tag k)) : Flavor k := by
  classical
  exact .pure (Finset.univ.filter (fun p : Tag k × Tag k => p.2 ∉ T₀))

def retainedBlocksEquiv {k : ℕ} (l : Tag k) (T₀ : Finset (Tag k)) :
    {q : TesterBlock k // blockRetained l (pureOutside T₀) q} ≃
      ({d : Tag k // l ∈ interval k d} × {t : Tag k // t ∉ T₀}) where
  toFun q := by
    rcases q with ⟨q,hq⟩
    cases q with
    | none => simp [blockRetained,pureOutside] at hq
    | some q =>
      have hh : l ∈ interval k q.1 ∧ q.2 ∉ T₀ := by simpa [blockRetained,pureOutside] using hq
      exact (⟨q.1,hh.1⟩,⟨q.2,hh.2⟩)
  invFun p := ⟨some (p.1.val,p.2.val),by simpa [blockRetained,pureOutside] using And.intro p.1.property p.2.property⟩
  left_inv q := by
    rcases q with ⟨q,hq⟩
    cases q with
    | none => simp [blockRetained,pureOutside] at hq
    | some q => rfl
  right_inv p := by rfl

end

end Lax342547.PureTesterRoom
end

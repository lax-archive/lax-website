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

open Lax342547.MomentSpace

def Component (Tag : Type) := {e : Finset Tag // e.card = 2}

variable {Tag V : Type} [AddCommGroup V] [Module Binary V]

end Lax342547.CutProfiles
end

-- Lax342547.TagGeometry
section
namespace Lax342547.TagGeometry

open Lax342547.MomentSpace

abbrev Tag (k : ℕ) := ZMod (2 * k + 1)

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

-- Lax342547.Atoms
section
namespace Lax342547.Atoms
end Lax342547.Atoms
end

-- Lax342547.StarRouting
section
namespace Lax342547.StarRouting

open Lax342547.MomentSpace Lax342547.ConcreteGeometry Lax342547.ConcreteCut

open Lax342547.TagGeometry Lax342547.CutProfiles Lax342547.Atoms

noncomputable def incidentEquiv {k : ℕ} (l : Tag k) :
    {t : Tag k // t ≠ l} ≃ {e : Component (Tag k) // l ∈ e.val} := by
  classical
  let f : {t : Tag k // t ≠ l} → {e : Component (Tag k) // l ∈ e.val} :=
    fun t => ⟨⟨{l, t.val}, Finset.card_pair t.property.symm⟩, by simp⟩
  apply Equiv.ofBijective f
  constructor
  · intro u v h
    apply Subtype.ext
    have hs : ({l, u.val} : Finset (Tag k)) = {l, v.val} :=
      congrArg (fun e : {e : Component (Tag k) // l ∈ e.val} => e.val.val) h
    have hu : u.val ∈ ({l, v.val} : Finset (Tag k)) := by rw [← hs]; simp
    simpa [u.property] using hu
  · intro e
    obtain ⟨a, b, hab, he⟩ := Finset.card_eq_two.mp e.val.property
    have hl : l = a ∨ l = b := by simpa only [he, Finset.mem_insert, Finset.mem_singleton] using e.property
    rcases hl with rfl | rfl
    · refine ⟨⟨b, hab.symm⟩, ?_⟩
      apply Subtype.ext
      exact Subtype.ext he.symm
    · refine ⟨⟨a, hab⟩, ?_⟩
      apply Subtype.ext
      apply Subtype.ext
      change ({l, a} : Finset (Tag k)) = e.val.val
      rw [he, Finset.pair_comm]

end Lax342547.StarRouting
end

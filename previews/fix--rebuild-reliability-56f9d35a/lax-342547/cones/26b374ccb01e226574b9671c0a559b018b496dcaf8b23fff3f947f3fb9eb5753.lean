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

open Lax342547.PushforwardWalsh

noncomputable def cellMass {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) (C : Ω → Prop) : ℝ := by
  classical
  exact ∑ ω, if C ω then ρ ω else 0

noncomputable def conditionalLaw {Ω : Type} [Fintype Ω] (ρ : Ω → ℝ) (C : Ω → Prop) : Ω → ℝ := by
  classical
  exact fun ω => (if C ω then ρ ω else 0) / cellMass ρ C

end Lax342547.RetainedImages
end

-- Lax342547.CollisionPruning
section
namespace Lax342547.CollisionPruning
end Lax342547.CollisionPruning
end

-- Lax342547.KeyMeasures
section
namespace Lax342547.KeyMeasures

noncomputable def keyMass {Ω Q : Type} [Fintype Ω]
    (ρ : Ω → ℝ) (key : Ω → Q) (accepted : Ω → Prop) (q : Q) : ℝ := by
  classical
  exact ∑ ω, if accepted ω ∧ key ω = q then ρ ω else 0

noncomputable def uniformDensity {Q : Type} [Fintype Q] (mass : Q → ℝ) : Q → ℝ :=
  fun q => Fintype.card Q * mass q

noncomputable def uniformOverlap {Q : Type} [Fintype Q] (a b : Q → ℝ) : ℝ :=
  (∑ q, uniformDensity a q * uniformDensity b q) / Fintype.card Q

end Lax342547.KeyMeasures
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging

open Lax342547.RetainedImages Lax342547.CollisionPruning

noncomputable def pairEventMass {ΩA ΩB : Type} [Fintype ΩA] [Fintype ΩB]
    (α : ΩA → ℝ) (β : ΩB → ℝ) (H : ΩA → ΩB → Prop) : ℝ := by
  classical
  exact ∑ a, ∑ b, if H a b then α a * β b else 0

noncomputable def recordMass {Ω C : Type} [Fintype Ω]
    (ρ : Ω → ℝ) (record : Ω → C) (accept : Ω → Prop) (c : C) : ℝ :=
  cellMass ρ (fun ω => accept ω ∧ record ω = c)

end Lax342547.CellAveraging
end

-- Lax342547.ParameterCellAveraging
section
namespace Lax342547.ParameterCellAveraging
end Lax342547.ParameterCellAveraging
end

-- Lax342547.RecordCollision
section
namespace Lax342547.RecordCollision

open Lax342547.KeyMeasures Lax342547.CellAveraging Lax342547.RetainedImages Lax342547.CollisionPruning

noncomputable def keyRecordMass {Ω Q C : Type} [Fintype Ω]
    (ρ : Ω → ℝ) (key : Ω → Q) (record : Ω → C) (accept : Ω → Prop) (q : Q) (c : C) : ℝ :=
  recordMass ρ (fun ω => (key ω,record ω)) accept (q,c)

end Lax342547.RecordCollision
end

-- Lax342547.FiniteCollision
section
namespace Lax342547.FiniteCollision

open Lax342547.RecordCollision Lax342547.KeyMeasures Lax342547.CellAveraging

open Lax342547.RetainedImages Lax342547.ParameterCellAveraging Lax342547.CollisionPruning

noncomputable def acceptedDensity {A Ω Q : Type} [Fintype A] [Fintype Ω]
    (p : A → ℝ) (ρ : Ω → ℝ) (key : A → Ω → Q) (accept : A → Ω → Prop) : Q → ℝ :=
  fun q => ∑ x, p x * keyMass ρ (key x) (accept x) q

axiom finite_collision_lower {A B ΩA ΩB Q C D : Type}
    [Fintype A] [Fintype B] [Fintype ΩA] [Fintype ΩB]
    [Fintype Q] [Nonempty Q] [Fintype C] [Fintype D]
    (p : A → ℝ) (q : B → ℝ) (α : ΩA → ℝ) (β : ΩB → ℝ)
    (keyA : A → ΩA → Q) (keyB : B → ΩB → Q)
    (recordA : A → B → ΩA → C) (recordB : B → A → ΩB → D)
    (acceptA : A → ΩA → Prop) (acceptB : B → ΩB → Prop)
    (H : ΩA → ΩB → Prop) (τ ε : ℝ)
    (hp : ∀ x, 0 ≤ p x) (hq : ∀ y, 0 ≤ q y)
    (hpsum : ∑ x, p x = 1) (hqsum : ∑ y, q y = 1)
    (hα : ∀ a, 0 ≤ α a) (hβ : ∀ b, 0 ≤ β b)
    (hαsum : ∑ a, α a ≤ 1) (hβsum : ∑ b, β b ≤ 1) (hτ : 0 < τ) (hε : 0 ≤ ε)
    (hloc : ∀ x y zc zd, zc.1 = zd.1 →
      τ ≤ keyRecordMass α (keyA x) (recordA x y) (acceptA x) zc.1 zc.2 →
      τ ≤ keyRecordMass β (keyB y) (recordB y x) (acceptB y) zd.1 zd.2 → ε ≤
        pairEventMass (conditionalLaw α (fun a => acceptA x a ∧ (keyA x a, recordA x y a) = zc))
          (conditionalLaw β (fun b => acceptB y b ∧ (keyB y b, recordB y x b) = zd)) H) :
    ε * (uniformOverlap (acceptedDensity p α keyA acceptA) (acceptedDensity q β keyB acceptB) -
      Fintype.card Q * (Fintype.card C + Fintype.card D : ℝ) * τ) / Fintype.card Q ≤
        pairEventMass α β H

end Lax342547.FiniteCollision
end

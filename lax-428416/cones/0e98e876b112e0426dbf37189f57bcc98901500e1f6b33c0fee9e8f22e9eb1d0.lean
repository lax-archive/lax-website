-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Dynamics.Flow
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Mathlib.Geometry.Manifold.VectorBundle.Tangent
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Topology.Maps.Proper.Basic

-- Lax428416.CoordinateFlows
section
namespace Lax428416.CoordinateFlows

open Set Metric

open scoped ContDiff Topology

/-- Local one-parameter group with the continuation law for composable times. -/
structure LocalFlow (X : Type*) [TopologicalSpace X] where
  domain : Set (ℝ × X)
  act : ℝ → X → X
  isOpen_domain : IsOpen domain
  continuousOn_act : ContinuousOn (Function.uncurry act) domain
  zero_mem : ∀ x, (0, x) ∈ domain
  act_zero : ∀ x, act 0 x = x
  compose : ∀ {s t : ℝ} {x : X}, (s, x) ∈ domain → (t, act s x) ∈ domain →
    (t + s, x) ∈ domain ∧ act (t + s) x = act t (act s x)

abbrev Coordinates (m : ℕ) := Fin m → ℝ

end Lax428416.CoordinateFlows
end

-- Lax428416.ControlledLifts
section
namespace Lax428416.ControlledLifts

open Set Filter Bundle Lax428416.CoordinateFlows

open scoped Topology Manifold ContDiff

/-- A proper control tube around a frontier point. Its lower flow transports
the retraction coordinate and keeps the radius fixed. -/
structure ContinuationTube {X : Type} [TopologicalSpace X] (S : Set X)
    (L : LocalFlow S) (q : X) where
  Y : Type
  [topology : TopologicalSpace Y]
  [hausdorff : T2Space Y]
  U : Set X
  neighborhood : U ∈ 𝓝 q
  c : U → Y
  proper : IsProperMap c
  lower : Flow ℝ Y
  radius : Y → ℝ
  invariant : ∀ t y, radius (lower t y) = radius y
  positive : ∀ u : U, u.val ∈ S → 0 < radius (c u)
  zero : ∀ u : U, u.val = q → radius (c u) = 0
  follows : ∀ y : S, ∀ u : U, u.val = y.val → ∀ᶠ h in 𝓝 (0 : ℝ),
    ∃ z : U, z.val = (L.act h y).val ∧ c z = lower h (c u)

attribute [instance] ContinuationTube.topology ContinuationTube.hausdorff

/-- Local control data along the reference stratum. A retraction together
with its radius separates the points of radius zero. -/
structure GluingTube {X : Type} [TopologicalSpace X] (act : ℝ → X → X) (x : X) where
  Y : Type
  [topology : TopologicalSpace Y]
  [hausdorff : T2Space Y]
  U : Set X
  neighborhood : U ∈ 𝓝 x
  c : U → Y
  proper : IsProperMap c
  lower : Flow ℝ Y
  follows : ∀ u : U, ∀ᶠ h in 𝓝 (0 : ℝ),
    ∃ z : U, z.val = act h u.val ∧ c z = lower h (c u)
  separates : ∀ t (u : U), c u = lower t (c ⟨x, mem_of_mem_nhds neighborhood⟩) → u.val = act t x

attribute [instance] GluingTube.topology GluingTube.hausdorff

axiom controlled_field_in_coordinates {d n k : ℕ} (m : Fin k → ℕ)
    (K O : Fin k → Set (Coordinates d)) (hK : ∀ i, IsClosed (K i)) (hO : ∀ i, IsOpen (O i))
    (inside : ∀ i, K i ⊆ O i) (cover : ∀ x, ∃ i, x ∈ K i)
    (A : ∀ i, Coordinates d → EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin (m i)))
    (b : ∀ i, Coordinates d → EuclideanSpace ℝ (Fin (m i)))
    (hA : ∀ i, ∀ x ∈ O i, ContDiffAt ℝ ∞ (A i) x)
    (hb : ∀ i, ∀ x ∈ O i, ContDiffAt ℝ ∞ (b i) x)
    (surj : ∀ i, ∀ x ∈ O i, Function.Surjective (A i x))
    (compatible : ∀ i j, i < j → ∀ y ∈ K i, y ∈ O j →
      ∃ B : EuclideanSpace ℝ (Fin (m j)) →ₗ[ℝ] EuclideanSpace ℝ (Fin (m i)),
        (A i y).toLinearMap = B.comp (A j y).toLinearMap ∧ b i y = B (b j y)) :
    ∃ v : Coordinates d → EuclideanSpace ℝ (Fin n), ContDiff ℝ ∞ v ∧
      ∀ i, ∀ y ∈ K i, A i y (v y) = b i y

end Lax428416.ControlledLifts
end

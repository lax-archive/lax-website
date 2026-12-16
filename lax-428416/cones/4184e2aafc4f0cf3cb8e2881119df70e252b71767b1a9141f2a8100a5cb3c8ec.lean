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

end Lax428416.ControlledLifts
end

-- Lax428416.ControlledSprays
section
namespace Lax428416.ControlledSprays

open Set Filter

open scoped Topology ContDiff

abbrev Bilinear (E F : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] := E →L[ℝ] E →L[ℝ] F

def RelatedAt {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (f : E → F)
    (A : Bilinear E E) (B : Bilinear F F) (x : E) : Prop :=
  ∀ v w, fderiv ℝ f x (A v w) + fderiv ℝ (fderiv ℝ f) x v w =
    B (fderiv ℝ f x v) (fderiv ℝ f x w)

axiom global_controlled_spray {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E] {k : ℕ} (W : Fin k → Type)
    [∀ i, NormedAddCommGroup (W i)] [∀ i, InnerProductSpace ℝ (W i)]
    [∀ i, FiniteDimensional ℝ (W i)] (K O : Fin k → Set E)
    (hK : ∀ i, IsClosed (K i)) (hO : ∀ i, IsOpen (O i)) (inside : ∀ i, K i ⊆ O i)
    (f : ∀ i, E → W i) (B : ∀ i, W i → Bilinear (W i) (W i))
    (hf : ∀ i, ∀ x ∈ O i, ContDiffAt ℝ ∞ (f i) x)
    (hB : ∀ i, ∀ x ∈ O i, ContDiffAt ℝ ∞ (B i) (f i x))
    (submersion : ∀ i, ∀ x ∈ O i, Function.Surjective (fderiv ℝ (f i) x))
    (nested : ∀ i j, i < j → ∀ x ∈ K i, x ∈ O j → ∃ g : W j → W i,
      f i =ᶠ[𝓝 x] g ∘ f j ∧ ContDiffAt ℝ ∞ g (f j x) ∧
      RelatedAt g (B j (f j x)) (B i (f i x)) (f j x)) :
    ∃ A : E → Bilinear E E, ContDiff ℝ ∞ A ∧
      ∀ i, ∀ x ∈ K i, RelatedAt (f i) (A x) (B i (f i x)) x

end Lax428416.ControlledSprays
end

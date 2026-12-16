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

def LiftsTranslation {X : Type*} [TopologicalSpace X] {m : ℕ}
    (L : LocalFlow X) (p : X → Coordinates m) (v : Coordinates m) : Prop :=
  ∀ t x, (t,x) ∈ L.domain → p (L.act t x) = p x + t • v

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

/-- Evaluate the flow belonging to the stratum of the initial point. -/
def stratumAct {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (G : ∀ i, Flow ℝ {x : X // label x = i}) (t : ℝ) (x : X) : X :=
  (G (label x) t ⟨x, rfl⟩).val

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

/-- Evaluate an individual stratum's local action at the initial point. -/
def localStratumAct {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (L : ∀ i, LocalFlow {x : X // label x = i}) (t : ℝ) (x : X) : X :=
  ((L (label x)).act t ⟨x, rfl⟩).val

/-- Stratumwise local lifts of a prescribed base translation, with control
tubes for continuation at the frontier and for continuity across strata. -/
structure ControlledTranslation {X : Type} [TopologicalSpace X] {m : ℕ}
    (p : X → Coordinates m) (v : Coordinates m) where
  index : Type
  label : X → index
  localFlow : ∀ i, LocalFlow {x : X // label x = i}
  lift : ∀ i, LiftsTranslation (localFlow i) (fun x => p x.val) v
  continuation : ∀ i, ∀ q ∈ closure {x : X | label x = i}, label q ≠ i →
    Nonempty (ContinuationTube {x : X | label x = i} (localFlow i) q)
  gluing : ∀ x, Nonempty (GluingTube (localStratumAct label localFlow) x)

axiom lift_controlled_translation {X : Type} [TopologicalSpace X] [T2Space X] {m : ℕ}
    (p : X → Coordinates m) (proper : IsProperMap p) (v : Coordinates m)
    (D : ControlledTranslation p v) :
    ∃ L : LocalFlow X, L.domain = univ ∧ LiftsTranslation L p v ∧
      ∀ t x, D.label (L.act t x) = D.label x

end Lax428416.ControlledLifts
end

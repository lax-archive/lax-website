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

/-- A control tube about a point in a fixed stratum. Its retraction and
radius commute locally with the given stratumwise integral curves. -/
structure RetractionTube {X ι : Type} [TopologicalSpace X] (label : X → ι)
    (L : ∀ i, LocalFlow {x : X // label x = i}) (q : X) where
  U : Set X
  neighborhood : U ∈ 𝓝 q
  retract : U → {x : X // label x = label q}
  radius : U → ℝ
  proper : IsProperMap (fun u => (retract u, radius u))
  fixes : ∀ u : U, label u.val = label q → (retract u).val = u.val
  nonneg : ∀ u, 0 ≤ radius u
  zero_iff : ∀ u : U, radius u = 0 ↔ label u.val = label q
  follows : ∀ u : U, ∀ᶠ h in 𝓝 (0 : ℝ), ∃ z : U,
    z.val = localStratumAct label L h u.val ∧
    retract z = (L (label q)).act h (retract u) ∧ radius z = radius u

axiom lift_of_retraction_tubes {X : Type} [TopologicalSpace X] [T2Space X] {m n : ℕ}
    (p : X → Coordinates m) (proper : IsProperMap p) (v : Coordinates m)
    (label : X → Fin n) (L : ∀ i, LocalFlow {x : X // label x = i})
    (lift : ∀ i, LiftsTranslation (L i) (fun x => p x.val) v)
    (frontier : ∀ i, ∀ q ∈ closure {x : X | label x = i}, label q ≤ i)
    (tubes : ∀ q, Nonempty (RetractionTube label L q)) :
    ∃ G : LocalFlow X, G.domain = univ ∧ LiftsTranslation G p v ∧
      ∀ t x, label (G.act t x) = label x

end Lax428416.ControlledLifts
end

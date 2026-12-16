-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Dynamics.Flow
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

axiom trivialization {X : Type} [TopologicalSpace X] {m : ℕ}
    (p : X → Coordinates m) (proper : IsProperMap p) (boundary : Set X)
    (L : Fin m → LocalFlow X) (lift : ∀ i, LiftsTranslation (L i) p (Pi.single i 1))
    (preserve : ∀ i t x, (t,x) ∈ (L i).domain → x ∈ boundary → (L i).act t x ∈ boundary) :
    ∃ e : X ≃ₜ Coordinates m × {x : X // p x = 0},
      ∀ x, (e x).1 = p x ∧ ((e x).2.val ∈ boundary ↔ x ∈ boundary)

end Lax428416.CoordinateFlows
end

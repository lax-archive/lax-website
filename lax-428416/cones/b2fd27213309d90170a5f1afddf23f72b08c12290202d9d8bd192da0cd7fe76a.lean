-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Implicit
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Dynamics.Flow
import Mathlib.Topology.LocallyClosed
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

-- Lax428416.SmoothStratumFlows
section
namespace Lax428416.SmoothStratumFlows

open CoordinateFlows Set

open scoped Topology ContDiff NNReal

variable {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

axiom integral_flow_in_chart {d : ℕ} {X A : Type} [TopologicalSpace X]
    [NormedAddCommGroup A] [NormedSpace ℝ A] (U : Set (Coordinates d)) (hU : IsOpen U)
    (e : X ≃ₜ U) (ι : X → A) (V : Coordinates d → Coordinates d) (W : X → A)
    (φ : Coordinates d → A) (chart : ∀ u : U, φ u.val = ι (e.symm u))
    (smooth : ∀ u ∈ U, ContDiffAt ℝ 1 V u)
    (field : ∀ u : U, ∃ D : Coordinates d →L[ℝ] A, HasFDerivAt φ D u.val ∧ D (V u.val) = W (e.symm u)) :
    ∃ L : LocalFlow X, (∀ x t, (t,x) ∈ L.domain →
      HasDerivAt (fun s => ι (L.act s x)) (W (L.act t x)) t) ∧
      ∀ x t, (t,x) ∈ L.domain → ∀ s ∈ uIcc 0 t, (s,x) ∈ L.domain

end Lax428416.SmoothStratumFlows
end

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

/-- A complete Lipschitz ambient flow that induces the prescribed tangent
field over its open patch and keeps stratum points on the stratum for the
whole time segment spent in the patch. -/
structure AmbientFlowPatch (U : Set E) (V : E → E) where
  region : Set E
  isOpen_region : IsOpen region
  field : E → E
  constant : ℝ≥0
  lipschitz : LipschitzWith constant field
  agrees : EqOn V field (region ∩ U)
  flow : LocalFlow E
  total : flow.domain = univ
  ode : ∀ x t, HasDerivAt (fun s => flow.act s x) (field (flow.act t x)) t
  stays : ∀ t x, x ∈ U → (∀ s ∈ uIcc 0 t, flow.act s x ∈ region) → ∀ s ∈ uIcc 0 t, flow.act s x ∈ U

axiom flow_of_ambient_patches {d : ℕ} (U : Set (Coordinates d)) (V : Coordinates d → Coordinates d)
    (patches : ∀ C : Set (Coordinates d), IsCompact C → C ⊆ U → ∃ B : AmbientFlowPatch U V, C ⊆ B.region) :
    ∃ L : LocalFlow U, (∀ x t, (t,x) ∈ L.domain →
      HasDerivAt (fun s => (L.act s x).val) (V (L.act t x).val) t) ∧
      ∀ x t, (t,x) ∈ L.domain → ∀ s ∈ uIcc 0 t, (s,x) ∈ L.domain

end Lax428416.SmoothStratumFlows
end

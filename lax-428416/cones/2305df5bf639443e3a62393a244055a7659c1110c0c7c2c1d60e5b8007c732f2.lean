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

def LiftsTranslation {X : Type*} [TopologicalSpace X] {m : ℕ}
    (L : LocalFlow X) (p : X → Coordinates m) (v : Coordinates m) : Prop :=
  ∀ t x, (t,x) ∈ L.domain → p (L.act t x) = p x + t • v

end Lax428416.CoordinateFlows
end

-- Lax428416.NormalCrossingFlows
section
namespace Lax428416.NormalCrossingFlows

open Set Filter Lax428416.CoordinateFlows

open scoped Topology ContDiff

/-- A coordinate subspace. A block of two real coordinates models one complex divisor. -/
def face {d : ℕ} (B : Finset (Fin d)) : Set (Coordinates d) := {x | ∀ j ∈ B, x j = 0}

/-- Submersivity on the smallest incident coordinate intersection. -/
def FaceSubmersion {d m k : ℕ} (D : Fin k → Finset (Fin d)) (p : Coordinates d → Coordinates m)
    (x : Coordinates d) : Prop :=
  ∀ c : Coordinates m, ∃ v : Coordinates d, (∀ i, x ∈ face (D i) → v ∈ face (D i)) ∧
    fderiv ℝ p x v = c

axiom coordinate_face_transport {d m k : ℕ} (U : Set (Coordinates d)) (op : IsOpen U)
    (D : Fin k → Finset (Fin d)) (p : Coordinates d → Coordinates m)
    (smooth : ∀ x ∈ U, ContDiffAt ℝ ∞ p x) (submersion : ∀ x ∈ U, FaceSubmersion D p x)
    (c : Coordinates m) :
    ∃ L : LocalFlow U, LiftsTranslation L (fun x => p x) c ∧
      ∀ i t x, (t,x) ∈ L.domain → x.val ∈ face (D i) → (L.act t x).val ∈ face (D i)

end Lax428416.NormalCrossingFlows
end

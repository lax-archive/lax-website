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

abbrev Coordinates (m : ℕ) := Fin m → ℝ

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

axiom horizontal_field {d m k : ℕ} (U : Set (Coordinates d)) (D : Fin k → Finset (Fin d))
    (p : Coordinates d → Coordinates m) (smooth : ∀ x ∈ U, ContDiffAt ℝ ∞ p x)
    (submersion : ∀ x ∈ U, FaceSubmersion D p x) (c : Coordinates m) :
    ∃ V : Coordinates d → Coordinates d, ∀ x ∈ U, ContDiffAt ℝ ∞ V x ∧
      fderiv ℝ p x (V x) = c ∧ ∀ i, x ∈ face (D i) → V x ∈ face (D i)

end Lax428416.NormalCrossingFlows
end

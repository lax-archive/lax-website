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

abbrev Coordinates (m : ℕ) := Fin m → ℝ

axiom smooth_horizontal_field {d n m : ℕ} (U : Set (Coordinates d))
    (A : Coordinates d → EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin m))
    (b : Coordinates d → EuclideanSpace ℝ (Fin m))
    (hA : ∀ x ∈ U, ContDiffAt ℝ ∞ A x) (hb : ∀ x ∈ U, ContDiffAt ℝ ∞ b x)
    (surj : ∀ x ∈ U, Function.Surjective (A x)) :
    ∃ η : Coordinates d → EuclideanSpace ℝ (Fin n),
      ∀ x ∈ U, ContDiffAt ℝ ∞ η x ∧ A x (η x) = b x

end Lax428416.CoordinateFlows
end

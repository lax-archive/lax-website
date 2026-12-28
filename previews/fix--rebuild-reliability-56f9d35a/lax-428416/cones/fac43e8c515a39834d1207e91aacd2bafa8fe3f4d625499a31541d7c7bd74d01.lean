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
end Lax428416.NormalCrossingFlows
end

-- Lax428416.CrossingRepresentatives
section
namespace Lax428416.CrossingRepresentatives

open Set Lax428416.CoordinateFlows Lax428416.NormalCrossingFlows

open scoped ContDiff

/-- Boolean selection of incident components, cut by a nonpositive level. -/
def selected {d k : ℕ} (S : Set (Coordinates d)) (B : Fin k → Set (Coordinates d))
    (P : Set (Fin k) → Prop) (h : S → ℝ) : Set S :=
  {x | P {i | x.val ∈ B i} ∧ h x ≤ 0}

end Lax428416.CrossingRepresentatives
end

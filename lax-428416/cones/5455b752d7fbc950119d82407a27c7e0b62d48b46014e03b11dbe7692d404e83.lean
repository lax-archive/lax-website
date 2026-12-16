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

/-- Smooth local parametrization of an embedded subset with an ambient coordinate inverse. -/
def EmbeddedChartAt {d : ℕ} (S : Set (Coordinates d)) (x : Coordinates d) : Prop :=
  ∃ (n : ℕ) (φ : Coordinates n → Coordinates d) (ψ : Coordinates d → Coordinates n),
    ContDiffAt ℝ ∞ φ (ψ x) ∧ ContDiffAt ℝ ∞ ψ x ∧ φ (ψ x) = x ∧
      (∀ᶠ y in 𝓝[S] x, φ (ψ y) = y) ∧
      ∀ᶠ u in 𝓝 (ψ x), φ u ∈ S ∧ ψ (φ u) = u

end Lax428416.NormalCrossingFlows
end

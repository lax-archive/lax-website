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

-- Lax428416.SmoothStratumFlows
section
namespace Lax428416.SmoothStratumFlows

open CoordinateFlows Set

open scoped Topology ContDiff NNReal

variable {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

/-- Local coordinates for an embedded stratum and the coordinate expression
of a tangent vector field. The inverse coordinate map extends to the ambient
space locally, as it does in a submanifold chart. -/
def HasTangentChartAt {d : ℕ} (S : Set (Coordinates d)) (V : Coordinates d → Coordinates d)
    (x : Coordinates d) : Prop :=
  ∃ (m : ℕ) (φ : Coordinates m → Coordinates d) (ψ : Coordinates d → Coordinates m)
    (v : Coordinates m → Coordinates m),
    ContDiffAt ℝ 2 φ (ψ x) ∧ ContDiffAt ℝ 1 ψ x ∧ ContDiffAt ℝ 1 v (ψ x) ∧
    φ (ψ x) = x ∧ (∀ᶠ y in 𝓝[S] x, φ (ψ y) = y) ∧
    ∀ᶠ u in 𝓝 (ψ x), φ u ∈ S ∧ fderiv ℝ φ u (v u) = V (φ u)

end Lax428416.SmoothStratumFlows
end

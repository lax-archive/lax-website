-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Topology.MetricSpace.Infsep

-- Lax363997.PointSets
section
namespace Lax363997.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

end Lax363997.PointSets
end

-- Lax363997.ClosePairs
section
namespace Lax363997.ClosePairs

open Lax363997.PointSets

/-- The sum `E_ρ(Q)` of `1 / |pq|` over all unordered pairs of points `p, q` of `Q` with `0 < |pq| ≤ ρ`.
It is written as one half of the sum over all ordered pairs `(p, q)` with `p ≠ q` and `|pq| ≤ ρ`. -/
noncomputable def energy (ρ : ℝ) (Q : Finset Plane) : ℝ :=
  (∑ e ∈ Q.offDiag with dist e.1 e.2 ≤ ρ, 1 / dist e.1 e.2) / 2

end Lax363997.ClosePairs
end

-- Lax363997.Packing
section
namespace Lax363997.Packing

open Lax363997.PointSets Lax363997.ClosePairs

/-- If the points of `Q` have pairwise distances at least `1`, then `E_ρ(Q) ≤ 4 |Q| ρ`. -/
axiom energy_le {Q : Finset Plane} (hQ : ∀ p ∈ Q, ∀ q ∈ Q, p ≠ q → 1 ≤ dist p q) {ρ : ℝ} (hρ : 0 < ρ) :
    energy ρ Q ≤ 4 * Q.card * ρ

end Lax363997.Packing
end

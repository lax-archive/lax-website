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

-- Lax363997.Strips
section
namespace Lax363997.Strips

open Lax363997.PointSets

/-- The closed strip of all points `x` with `a ≤ ⟨x, u⟩ ≤ b`. If `u` is a unit vector and `a ≤ b`,
then `b - a` is its width. -/
def strip (u : Plane) (a b : ℝ) : Set Plane :=
  {x | a ≤ inner ℝ x u ∧ inner ℝ x u ≤ b}

end Lax363997.Strips
end

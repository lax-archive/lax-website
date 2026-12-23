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

-- Lax363997.GeneratedHoles
section
namespace Lax363997.GeneratedHoles

open Lax363997.PointSets

open Classical in
/-- The number of vertices of the convex hull of `P`. -/
noncomputable def numVertices (P : Finset Plane) : ℕ :=
  (P.filter fun p => p ∉ convexHull ℝ ((P \ {p} : Finset Plane) : Set Plane)).card

end Lax363997.GeneratedHoles
end

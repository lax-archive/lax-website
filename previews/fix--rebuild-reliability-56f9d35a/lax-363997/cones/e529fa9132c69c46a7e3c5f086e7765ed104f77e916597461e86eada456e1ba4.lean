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

-- Lax363997.ColouredSets
section
namespace Lax363997.ColouredSets

open Lax363997.PointSets

open Classical in
/-- The number of monochromatic triangles with vertices in `P` and with at most `s` interior points. A
triangle is represented by the set `T` of its vertices. -/
noncomputable def numTriangles {C : Type*} (χ : Plane → C) (s : ℕ) (P : Finset Plane) : ℕ :=
  (P.powerset.filter fun T : Finset Plane => T.card = 3 ∧ (∀ x ∈ T, ∀ y ∈ T, χ x = χ y) ∧
    (P.filter fun p => p ∈ convexHull ℝ (T : Set Plane) ∧ p ∉ T).card ≤ s).card

end Lax363997.ColouredSets
end

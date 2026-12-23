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

-- Lax363997.MonochromaticPolygons
section
namespace Lax363997.MonochromaticPolygons

open Lax363997.PointSets

open Classical in
/-- The number of sets `T` of `r` points of `P` of the same colour which are the vertex set of a polygon with at
most `s` points of `P` in its interior. Here `R T A` means that `A` is the interior of a polygon with vertex
set `T`. -/
noncomputable def numPolygons {C : Type*} (R : Finset Plane → Set Plane → Prop) (χ : Plane → C)
    (r s : ℕ) (P : Finset Plane) : ℕ :=
  (P.powerset.filter fun T : Finset Plane => T.card = r ∧ (∀ x ∈ T, ∀ y ∈ T, χ x = χ y) ∧
    ∃ A, R T A ∧ (P.filter fun p => p ∈ A).card ≤ s).card

end Lax363997.MonochromaticPolygons
end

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

/-- `P` is in general position: no three points of `P` lie on a line. -/
def GeneralPosition (P : Finset Plane) : Prop :=
  ∀ a ∈ P, ∀ b ∈ P, ∀ c ∈ P, a ≠ b → a ≠ c → b ≠ c →
    ¬ Collinear ℝ ({a, b, c} : Set Plane)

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

/-- The number `s(c)` of interior points in the theorems on point sets with `c` colours: it is `c - 2` for
`c ≤ 3` and `c - 3` for `c ≥ 4`. -/
def interiorPoints (c : ℕ) : ℕ := if c ≤ 3 then c - 2 else c - 3

end Lax363997.ColouredSets
end

-- Lax363997.AlmostEmptyTriangle
section
namespace Lax363997.AlmostEmptyTriangle

open Lax363997.PointSets Lax363997.ColouredSets

/-- For `c ≥ 2` there is a number `g` such that every set of `g` points coloured with `c` colours
determines a monochromatic triangle with at most `s(c)` interior points. -/
axiom exists_triangle (c : ℕ) (hc : 2 ≤ c) :
    ∃ g : ℕ, ∀ (χ : Plane → Fin c) (Q : Finset Plane), GeneralPosition Q → Q.card = g →
      0 < numTriangles χ (interiorPoints c) Q

end Lax363997.AlmostEmptyTriangle
end

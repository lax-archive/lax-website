-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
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

/-- The diameter of a point set: the largest distance between two of its points. -/
noncomputable def diam (Q : Finset Plane) : ℝ :=
  Metric.diam (Q : Set Plane)

/-- The smallest distance between two different points of a point set. -/
noncomputable def minDist (Q : Finset Plane) : ℝ :=
  Set.infsep (Q : Set Plane)

/-- The spread of a point set. -/
noncomputable def spread (Q : Finset Plane) : ℝ :=
  diam Q / minDist Q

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

-- Lax363997.MonochromaticTriangles
section
namespace Lax363997.MonochromaticTriangles

open Lax363997.PointSets Lax363997.ColouredSets Real

/-- `c ≥ 2` colours: there are at least `⌊n / g⌋⁴ / (4 π² n Δ²)` monochromatic triangles with at most `s(c)`
interior points, where `g ≥ 2` depends only on `c`. -/
axiom many_triangles (c : ℕ) (hc : 2 ≤ c) :
    ∃ g : ℕ, 2 ≤ g ∧ ∀ (χ : Plane → Fin c) (P : Finset Plane), GeneralPosition P →
      ((P.card / g : ℕ) : ℝ) ^ 4 / (4 * π ^ 2 * P.card * spread P ^ 2) ≤
        numTriangles χ (interiorPoints c) P

end Lax363997.MonochromaticTriangles
end

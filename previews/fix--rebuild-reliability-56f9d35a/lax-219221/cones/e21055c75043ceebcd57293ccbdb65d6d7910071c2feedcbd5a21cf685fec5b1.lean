-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Independent
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional

-- Lax219221.PointSets
section
namespace Lax219221.PointSets

/-- The Euclidean plane. -/
abbrev Plane : Type := EuclideanSpace ℝ (Fin 2)

end Lax219221.PointSets
end

-- Lax219221.LatticePolygons
section
namespace Lax219221.LatticePolygons

open Lax219221.PointSets

/-- The determinant of two integer vectors. -/
def det (v w : ℤ × ℤ) : ℤ := v.1 * w.2 - v.2 * w.1

/-- The lattice point `A + c v + h w`. -/
def co (A v w : ℤ × ℤ) (c h : ℤ) : ℤ × ℤ := (A.1 + c * v.1 + h * w.1, A.2 + c * v.2 + h * w.2)

/-- `S` lies on two consecutive parallel lattice lines. -/
def TwoLines (S : Finset (ℤ × ℤ)) : Prop :=
  ∃ A v w : ℤ × ℤ, det v w = 1 ∧ ∀ z ∈ S, ∃ i h : ℤ, (h = 0 ∨ h = 1) ∧ z = co A v w i h

/-- `S` consists of the vertices of a lattice triangle of area `2` with one lattice point in the
interior of each side, and of some of these three points. -/
def ThreeLines (S : Finset (ℤ × ℤ)) : Prop :=
  ∃ A v w : ℤ × ℤ, det v w = 1 ∧ co A v w 0 0 ∈ S ∧ co A v w 2 0 ∈ S ∧ co A v w 0 2 ∈ S ∧
    ∀ z ∈ S, ∃ i j : ℤ, 0 ≤ i ∧ 0 ≤ j ∧ i + j ≤ 2 ∧ z = co A v w i j

/-- A lattice point as a point of the plane. -/
noncomputable def lp (A : ℤ × ℤ) : Plane := !₂[(A.1 : ℝ), (A.2 : ℝ)]

/-- The lemma: no lattice point lies in the interior of the convex hull of `S`. -/
axiom twoLines_or_threeLines {S : Finset (ℤ × ℤ)}
    (hS : ∀ q : ℤ × ℤ, lp q ∉ interior (convexHull ℝ (lp '' (S : Set (ℤ × ℤ))))) :
    TwoLines S ∨ ThreeLines S

end Lax219221.LatticePolygons
end

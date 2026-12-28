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

/-- The point `p` lies to the left of `q`, or below `q` on the same vertical line. -/
def Before (p q : Plane) : Prop := p 0 < q 0 ∨ (p 0 = q 0 ∧ p 1 < q 1)

/-- The determinant of two vectors. It is positive if and only if `v` lies on the left hand side of
the line which is spanned and directed by `u`. -/
def det (u v : Plane) : ℝ := u 0 * v 1 - u 1 * v 0

/-- `p` is the leftmost point of `H` (the lower one, if there are two), and `q`, `q'` are the
neighbours of `p` on the boundary of the convex hull of `H`: all other points of `H` lie on the
left hand side of the line from `p` to `q` and on the right hand side of the line from `p` to
`q'`. -/
structure IsCorner (H : Finset Plane) (p q q' : Plane) : Prop where
  p_mem : p ∈ H
  q_mem : q ∈ H
  q'_mem : q' ∈ H
  q_ne : q ≠ p
  q'_ne : q' ≠ p
  before : ∀ r ∈ H, r ≠ p → Before p r
  left : ∀ r ∈ H, r ≠ p → r ≠ q → 0 < det (q - p) (r - p)
  right : ∀ r ∈ H, r ≠ p → r ≠ q' → 0 < det (r - p) (q' - p)

end Lax363997.GeneratedHoles
end

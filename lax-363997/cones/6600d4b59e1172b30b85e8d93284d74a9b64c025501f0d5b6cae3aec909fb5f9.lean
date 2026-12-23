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

end Lax363997.GeneratedHoles
end

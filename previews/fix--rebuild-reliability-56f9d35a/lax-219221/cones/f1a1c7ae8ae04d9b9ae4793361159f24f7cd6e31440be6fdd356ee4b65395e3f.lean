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

/-- A lattice point as a point of the plane. -/
noncomputable def lp (A : ℤ × ℤ) : Plane := !₂[(A.1 : ℝ), (A.2 : ℝ)]

end Lax219221.LatticePolygons
end

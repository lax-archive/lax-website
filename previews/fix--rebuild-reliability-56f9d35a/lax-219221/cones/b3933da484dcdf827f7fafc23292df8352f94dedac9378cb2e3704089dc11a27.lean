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

/-- `q` is a lattice point strictly between `A` and `B`. -/
def Btw (A B q : ℤ × ℤ) : Prop :=
  ∃ v w : ℤ × ℤ, det v w = 1 ∧ ∃ i s : ℤ, 0 < i ∧ i < s ∧ q = co A v w i 0 ∧ B = co A v w s 0

end Lax219221.LatticePolygons
end

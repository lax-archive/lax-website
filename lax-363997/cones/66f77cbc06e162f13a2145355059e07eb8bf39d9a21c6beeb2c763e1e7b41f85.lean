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
end Lax363997.PointSets
end

-- Lax363997.ColouredSets
section
namespace Lax363997.ColouredSets

open Lax363997.PointSets

/-- The number `s(c)` of interior points in the theorems on point sets with `c` colours: it is `c - 2` for
`c ≤ 3` and `c - 3` for `c ≥ 4`. -/
def interiorPoints (c : ℕ) : ℕ := if c ≤ 3 then c - 2 else c - 3

end Lax363997.ColouredSets
end

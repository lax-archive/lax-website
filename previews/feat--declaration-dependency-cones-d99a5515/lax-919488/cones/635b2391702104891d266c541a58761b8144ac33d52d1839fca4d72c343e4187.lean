-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Topology.Constructions.SumProd

-- Lax919488.FacePairings
section
namespace Lax919488
end Lax919488

namespace Lax919488.FacePairings
end Lax919488.FacePairings

namespace Lax919488.FacePairings.Diagram
end Lax919488.FacePairings.Diagram

namespace Lax919488.FacePairings.Side
end Lax919488.FacePairings.Side

namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing
end

-- Lax919488.StackedPillows
section
namespace Lax919488.StackedPillows.refine
end Lax919488.StackedPillows.refine

namespace Lax919488.StackedPillows.seam
end Lax919488.StackedPillows.seam

namespace Lax919488.StackedPillows

open FacePairings

/-- The number of pillows in equation (1), truncated at zero. -/
def layers (n : ℕ) := 2 * Nat.clog 2 n - 1

/-- A zero-dimensional triangulation needs no pillows. -/
def depth (d n : ℕ) := if d = 0 then 0 else layers n

end Lax919488.StackedPillows
end

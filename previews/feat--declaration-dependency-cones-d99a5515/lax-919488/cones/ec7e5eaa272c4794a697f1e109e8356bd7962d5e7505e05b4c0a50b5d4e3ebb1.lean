-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card
import Mathlib.Topology.Constructions.SumProd

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

end Lax919488.FacePairings
end

-- Lax919488.MultigraphTwinWidth
section
namespace Lax919488.MultigraphTwinWidth
end Lax919488.MultigraphTwinWidth

namespace Lax919488.MultigraphTwinWidth.ContractionSequence
end Lax919488.MultigraphTwinWidth.ContractionSequence

namespace Lax919488.MultigraphTwinWidth.Entry
end Lax919488.MultigraphTwinWidth.Entry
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

end Lax919488.StackedPillows
end

-- Lax919488.RefinementSize
section
namespace Lax919488.RefinementSize

open FacePairings StackedPillows MultigraphTwinWidth

variable {d n m : ℕ} (T : Diagram d (Fin n) (Fin m))

axiom logarithmic_bound (d n : ℕ) (hd : 1 ≤ d) (hn : 2 ≤ n) :
  ((n + (d+1)*n*layers n : ℕ) : ℝ) ≤ 7 * d * n * Real.logb 2 n

end Lax919488.RefinementSize
end

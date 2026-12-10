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

abbrev Joint (d : ℕ) (E : Type) (s : ℕ) := E × (Fin (s+1) ⊕ (Fin s × Fin d))

end Lax919488.StackedPillows
end

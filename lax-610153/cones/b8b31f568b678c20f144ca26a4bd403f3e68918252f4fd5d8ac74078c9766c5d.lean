-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.TimeRanges
section
namespace Lax610153.TimeRanges
end Lax610153.TimeRanges
end

-- Lax610153.Walks
section
namespace Lax610153.Walks
end Lax610153.Walks
end

-- Lax610153.Orientation
section
namespace Lax610153.Orientation
end Lax610153.Orientation
end

-- Lax610153.Paths
section
namespace Lax610153.Paths
end Lax610153.Paths
end

-- Lax610153.Bands
section
namespace Lax610153.Bands
end Lax610153.Bands
end

-- Lax610153.Traversals
section
namespace Lax610153.Traversals
end Lax610153.Traversals
end

-- Lax610153.ItineraryWindows
section
namespace Lax610153.ItineraryWindows
end Lax610153.ItineraryWindows
end

-- Lax610153.Readings
section
namespace Lax610153.Readings

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Orientation

open Lax610153.Paths Lax610153.Bands Lax610153.ItineraryWindows Lax610153.Traversals

open scoped Classical

variable {α : Type}

abbrev Side (k : ℕ) (α : Type) := α × (Fin (k+1) → α)

abbrev Symbol (k : ℕ) (α : Type) := Side k α × Side k α

end Lax610153.Readings
end

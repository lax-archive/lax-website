-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Interval
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Order.Interval.Set.OrdConnectedComponent
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions
end Lax610153.Definitions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines

open Lax610153.Definitions Lax610153.Ranking

structure Segment where
  vertical : Bool
  lo : ℝ
  hi : ℝ
  level : ℝ
  length_pos : lo < hi

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors
end Lax610153.Sectors
end

-- Lax610153.Groups
section
namespace Lax610153.Groups

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions

open Lax610153.Sectors Lax610153.Mixed

abbrev Cell := Box ℝ

end Lax610153.Groups
end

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

-- Lax610153.Availability
section
namespace Lax610153.Availability
end Lax610153.Availability
end

-- Lax610153.Deletions
section
namespace Lax610153.Deletions
end Lax610153.Deletions
end

-- Lax610153.Versions
section
namespace Lax610153.Versions
end Lax610153.Versions
end

-- Lax610153.Levels
section
namespace Lax610153.Levels
end Lax610153.Levels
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

-- Lax610153.WindowTests
section
namespace Lax610153.WindowTests

open Lax610153.Traversals Lax610153.Readings Lax610153.TimeRanges

open Lax610153.Availability Lax610153.Deletions Lax610153.Walks

variable {α : Type} [Fintype α] {s m : ℕ}

abbrev Alphabet (s : ℕ) (α : Type) [Fintype α] :=
  Fin (Fintype.card (Fin (6*s+1) → Option α))

end Lax610153.WindowTests
end

-- Lax610153.ReturnTests
section
namespace Lax610153.ReturnTests
end Lax610153.ReturnTests
end

-- Lax610153.StripPolicy
section
namespace Lax610153.StripPolicy

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Paths Lax610153.Groups

open Lax610153.ItineraryWindows Lax610153.Readings Lax610153.Traversals

open Lax610153.Orientation Lax610153.Bands Lax610153.ReturnTests Lax610153.Extensions

open Lax610153.WindowTests Lax610153.Availability Lax610153.Spines

open Lax610153.Levels Lax610153.Versions

open scoped Classical

abbrev Letters (N k : ℕ) := Symbol k (Fin (N+1))

abbrev Codes (N k s : ℕ) := Alphabet s (Letters N k)

variable {m s : ℕ} {ι : Type} {S : ι → Segment} {B : Cell}

end Lax610153.StripPolicy
end

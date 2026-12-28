-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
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

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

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

-- Lax610153.Combs
section
namespace Lax610153.Combs
end Lax610153.Combs
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def boxSet (A : Box ℝ) : Region :=
  Set.Icc A.x.lo A.x.hi ×ˢ Set.Icc A.y.lo A.y.hi

end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Combs Lax610153.Regions

structure Rod where
  label : ℕ
  bar : Segment

end Lax610153.Extensions
end

-- Lax610153.Lines
section
namespace Lax610153.Lines
end Lax610153.Lines
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines Lax610153.Mixed

abbrev Dir := Bool × Bool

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

-- Lax610153.Patterns
section
namespace Lax610153.Patterns

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions Lax610153.Sectors

open Lax610153.Groups Lax610153.Mixed

def coord (p : Point) (v : Bool) := if v then p.1 else p.2

def sign (d : Dir) (v : Bool) := if v then d.1 else d.2

end Lax610153.Patterns
end

-- Lax610153.Panels
section
namespace Lax610153.Panels
end Lax610153.Panels
end

-- Lax610153.Banks
section
namespace Lax610153.Banks

open Lax610153.Definitions Lax610153.Extensions Lax610153.Regions

open Lax610153.Groups Lax610153.Patterns

def positive (i : Rod) (R : Cell) : Prop :=
  ∀ p ∈ boxSet R, i.bar.level ≤ coord p i.bar.vertical

end Lax610153.Banks
end

-- Lax610153.Arms
section
namespace Lax610153.Arms
end Lax610153.Arms
end

-- Lax610153.Ports
section
namespace Lax610153.Ports
end Lax610153.Ports
end

-- Lax610153.Shapes
section
namespace Lax610153.Shapes
end Lax610153.Shapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps
end Lax610153.Sweeps
end

-- Lax610153.Transfer
section
namespace Lax610153.Transfer

open Lax610153.Extensions Lax610153.Ports Lax610153.Groups Lax610153.Banks

open scoped Classical

abbrev Entry := Set Cell × Rod

noncomputable def physical (z : Entry) : Rod × Bool :=
  (z.2, decide (∀ R ∈ z.1, positive z.2 R))

open Lax610153.Panels Lax610153.Arms

end Lax610153.Transfer
end

-- Lax610153.Schedules
section
namespace Lax610153.Schedules
end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces
end Lax610153.Pieces
end

-- Lax610153.Slices
section
namespace Lax610153.Slices

open Lax610153.Definitions Lax610153.Extensions Lax610153.Sectors

open Lax610153.Arms Lax610153.Shapes Lax610153.Patterns Lax610153.Sweeps

open Lax610153.Schedules Lax610153.Pieces

inductive Motion
| flat (v : Bool) (l r b t : ℝ)
| bent (o : Point) (a : Dir) (l r : Point) (f : ℝ ≃o ℝ)

namespace Motion

end Motion

end Lax610153.Slices
end

-- Lax610153.Predecessor
section
namespace Lax610153.Predecessor
end Lax610153.Predecessor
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

open Lax610153.Groups Lax610153.Extensions Lax610153.Patterns Lax610153.Transfer

open Lax610153.Slices Lax610153.TimeRanges Lax610153.Predecessor Lax610153.Walks

def rising (m : Motion) (i : Rod) : Bool :=
  match m with
  | .flat .. => true
  | .bent _ a _ _ _ => sign a (!i.bar.vertical)

def ccw (v side : Bool) : Bool := v ^^ side

noncomputable def sense (m : Motion) (e : Entry) : Bool :=
  (rising m e.2 == ccw e.2.bar.vertical (physical e).2)

end Lax610153.Orientation
end

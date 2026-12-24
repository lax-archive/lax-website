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

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines
end Lax610153.Spines
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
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

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Extensions Lax610153.Lines

structure Labels where
  south : Option ℕ
  east : Option ℕ
  north : Option ℕ
  west : Option ℕ

end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions Lax610153.Lines Lax610153.Mixed

abbrev Dir := Bool × Bool

def edge (I : Interval ℝ) (a : Bool) := if a then I.lo else I.hi

def corner (R : Box ℝ) (d : Dir) : Point := (edge R.x d.1, edge R.y d.2)

def horizontal (L : Labels) (d : Dir) := if d.2 then L.south else L.north

def vertical (L : Labels) (d : Dir) := if d.1 then L.west else L.east

def MixedAt (L : Labels) (d : Dir) := horizontal L d ≠ vertical L d

end Lax610153.Sectors
end

-- Lax610153.Groups
section
namespace Lax610153.Groups

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions

open Lax610153.Sectors Lax610153.Mixed

abbrev Cell := Box ℝ

abbrev Incidence := Cell × Dir

end Lax610153.Groups
end

-- Lax610153.Patterns
section
namespace Lax610153.Patterns
end Lax610153.Patterns
end

-- Lax610153.Orders
section
namespace Lax610153.Orders

open Lax610153.Definitions Lax610153.Extensions Lax610153.Patterns

open Lax610153.Groups Lax610153.Sectors Lax610153.Mixed

open scoped Classical

def ends (C : Set Cell) (L : Cell → Labels) : Set Incidence :=
  {z | z.1 ∈ C ∧ MixedAt (L z.1) z.2}

end Lax610153.Orders
end

-- Lax610153.Panels
section
namespace Lax610153.Panels
end Lax610153.Panels
end

-- Lax610153.Arms
section
namespace Lax610153.Arms
end Lax610153.Arms
end

-- Lax610153.Fragments
section
namespace Lax610153.Fragments

open Lax610153.Extensions Lax610153.Sectors Lax610153.Mixed Lax610153.Groups

open Lax610153.Orders Lax610153.Arms Lax610153.Panels

def exits (C : Set Cell) (L : Cell → Labels) : Set Incidence :=
  {z ∈ ends C L | ¬ ∃ Q ∈ C, z.1 ≠ Q ∧ ∃ a, corner z.1 z.2 = corner Q a}

end Lax610153.Fragments
end

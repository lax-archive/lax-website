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

end Lax610153.Groups
end

-- Lax610153.Patterns
section
namespace Lax610153.Patterns

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions Lax610153.Sectors

open Lax610153.Groups Lax610153.Mixed

def coord (p : Point) (v : Bool) := if v then p.1 else p.2

def nameAt (L : Labels) (d : Dir) (v : Bool) :=
  if v then vertical L d else horizontal L d

def spineAt (M : Set Rod) (a : Option ℕ) (v : Bool) (x : ℝ) : Prop :=
  ∃ i ∈ M, some i.label = a ∧ i.bar.vertical = v ∧ i.bar.level = x

def onSpine (M : Set Rod) (R : Cell) (L : Labels) (d : Dir) (v : Bool) : Prop :=
  spineAt M (nameAt L d v) v (coord (corner R d) v)

def LocalRule (M : Set Rod) (R : Cell) (L : Labels) : Prop :=
  ∀ d : Dir, (¬ MixedAt L d → onSpine M R L d false ∨ onSpine M R L d true) ∧
    (MixedAt L d → ¬ (onSpine M R L d false ∧ onSpine M R L d true))

end Lax610153.Patterns
end

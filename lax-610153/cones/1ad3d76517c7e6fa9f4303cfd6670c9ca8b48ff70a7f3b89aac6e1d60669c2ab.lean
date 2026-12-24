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

structure Tip where
  rod : Rod
  high : Bool

def along (s : Segment) (x : ℝ) : Point :=
  if s.vertical then (s.level, x) else (x, s.level)

noncomputable def position (e : Tip) (t : ℝ) : ℝ :=
  if e.high then e.rod.bar.hi + t else e.rod.bar.lo - t

noncomputable def ray (e : Tip) (t : ℝ) : Point := along e.rod.bar (position e t)

structure Stroke where
  tip : Tip
  len : ℝ
  pos : 0 < len

end Lax610153.Extensions
end

-- Lax610153.Lines
section
namespace Lax610153.Lines

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

def stops (i : Rod) (E : Set Stroke) : Region :=
  (fun w => ray w.tip w.len) '' {w ∈ E | w.tip.rod = i}

end Lax610153.Lines
end

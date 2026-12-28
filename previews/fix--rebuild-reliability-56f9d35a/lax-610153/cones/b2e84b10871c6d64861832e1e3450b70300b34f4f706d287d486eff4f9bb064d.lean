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
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas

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

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.OriginalSegments
section
namespace Lax610153.OriginalSegments

open Lax610153.Definitions

structure Segment where
  vertical : Bool
  lo : ℚ
  hi : ℚ
  level : ℚ
  length_pos : lo < hi

def first (s : Segment) : Point :=
  if s.vertical then (s.level,s.lo) else (s.lo,s.level)

end Lax610153.OriginalSegments
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Basic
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

abbrev Family (n : ℕ) := Finset (Fin n)

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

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

def projection (touch : Bool) (lo hi : ℝ) : Set ℝ :=
  if touch then Set.Ioo lo hi else Set.Icc lo hi

def locus (touch : Bool) (s : Segment) : Region :=
  if s.vertical then {(s.level : ℝ)} ×ˢ projection touch s.lo s.hi
  else projection touch s.lo s.hi ×ˢ {(s.level : ℝ)}

end Lax610153.OriginalSegments
end

-- Lax610153.SegmentBands
section
namespace Lax610153.SegmentBands
end Lax610153.SegmentBands
end

-- Lax610153.WeightedAlgorithm
section
namespace Lax610153.WeightedAlgorithm
end Lax610153.WeightedAlgorithm
end

-- Lax610153.SegmentReduction
section
namespace Lax610153.SegmentReduction

open Lax610153.Ranking Lax610153.Definitions Lax610153.OriginalSegments

open Lax610153.SegmentBands Lax610153.WeightedAlgorithm

variable (touch : Bool) {n : ℕ} (S : Fin n → Segment)

def independent (X : Family n) : Prop :=
  (X : Set (Fin n)).PairwiseDisjoint fun i => locus touch (S i)

end Lax610153.SegmentReduction
end

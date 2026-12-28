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

end Lax610153.OriginalSegments
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.SegmentBands
section
namespace Lax610153.SegmentBands

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.OriginalSegments

abbrev EventKey := ℚ ×ₗ (ℕ ×ₗ ℕ)

def endpointKind (touch upper : Bool) : ℕ := if touch = upper then 0 else 2

def endpointKey (touch : Bool) {n : ℕ} (S : Fin n → Segment) (i : Fin n)
    (upper : Bool) : EventKey :=
  toLex ((if upper then (S i).hi else (S i).lo), toLex (endpointKind touch upper, i.val))

def supportKey (q : ℚ) : EventKey := toLex (q, toLex (1,0))

/-- The Boolean axis is false for the x-axis and true for the y-axis. -/
def events (touch : Bool) {n : ℕ} (S : Fin n → Segment) (v : Bool) : Finset EventKey :=
  Finset.univ.biUnion fun i =>
    if (S i).vertical = v then {endpointKey touch S i false, endpointKey touch S i true}
    else {supportKey (S i).level}

def eventRank (K : Finset EventKey) (a : EventKey) : ℕ :=
  4*(K.filter fun b => b < a).card

def bandCenter (touch : Bool) {n : ℕ} (S : Fin n → Segment) (v : Bool) (q : ℚ) : ℝ :=
  eventRank (events touch S v) (supportKey q)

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

noncomputable def ordinate (v : Bool) (q : ℚ) (x : ℝ) : ℝ :=
  bandCenter touch S v q + 1 - 1 / (max 0 x + 1)

end Lax610153.SegmentReduction
end

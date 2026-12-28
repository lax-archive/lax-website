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

def endpointLE (touch : Bool) (a b : ℚ) : Bool :=
  if touch then decide (a < b) else decide (a ≤ b)

def transverse (touch : Bool) (h v : Segment) : Bool :=
  (endpointLE touch h.lo v.level && endpointLE touch v.level h.hi) &&
    (endpointLE touch v.lo h.level && endpointLE touch h.level v.hi)

def conflict (touch : Bool) (a b : Segment) : Bool :=
  match a.vertical, b.vertical with
  | false, false | true, true =>
      decide (a.level = b.level) &&
        (endpointLE touch a.lo b.hi && endpointLE touch b.lo a.hi)
  | false, true => transverse touch a b
  | true, false => transverse touch b a

def compatible (touch : Bool) (a b : Segment) : Bool := !conflict touch a b

end Lax610153.OriginalSegments
end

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

def eventRank (K : Finset EventKey) (a : EventKey) : ℕ :=
  4*(K.filter fun b => b < a).card

end Lax610153.SegmentBands
end

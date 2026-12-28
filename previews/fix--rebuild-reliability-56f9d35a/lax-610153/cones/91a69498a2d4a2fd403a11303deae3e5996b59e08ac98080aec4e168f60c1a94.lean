-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Combinatorics.SimpleGraph.Acyclic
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

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.PlanarBags
section
namespace Lax610153.PlanarBags
end Lax610153.PlanarBags
end

-- Lax610153.TileGroups
section
namespace Lax610153.TileGroups

open Lax610153.Definitions Lax610153.PlanarBags

open scoped Classical

/-- The region occupied by the tiles in one group. -/
def tileUnion (A : Finset Region) : Region := ⋃ R ∈ A, R

end Lax610153.TileGroups
end

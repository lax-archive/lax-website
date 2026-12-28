-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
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
end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines
end Lax610153.Spines
end

-- Lax610153.PlanarBags
section
namespace Lax610153.PlanarBags

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines

/-- A tree decomposition records edge coverage and connected bag occurrences.
The bag assigned to a graph vertex is specified separately. -/
structure RimTreeDecomposition {N V : Type*} (G : SimpleGraph V) (T : SimpleGraph N)
    (bag : N → Finset V) : Prop where
  tree : T.IsTree
  connected : ∀ v, (T.induce {n | v ∈ bag n}).Preconnected
  covered : ∀ ⦃v w⦄, G.Adj v w → ∃ n, v ∈ bag n ∧ w ∈ bag n

end Lax610153.PlanarBags
end

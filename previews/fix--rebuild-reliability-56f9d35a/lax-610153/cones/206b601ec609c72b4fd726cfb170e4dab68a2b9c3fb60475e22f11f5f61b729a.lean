-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Set.Disjoint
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

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

def east (p : Site) : Site := (p.1+1,p.2)

def north (p : Site) : Site := (p.1,p.2+1)

end Lax610153.CellGrid
end

-- Lax610153.TriangleGrid
section
noncomputable section

namespace Lax610153.TriangleGrid

open Lax610153.CellGrid

abbrev Link := Site × Fin 3

/-- Links cross a diagonal, a vertical side or a horizontal side.
Only sides with two incident triangles are included. -/
def links (a b : ℤ) : Finset Link :=
  ((Finset.Icc 0 a ×ˢ Finset.Icc 0 b) ×ˢ {0}) ∪
  ((Finset.Icc 1 a ×ˢ Finset.Icc 0 b) ×ˢ {1}) ∪
  ((Finset.Icc 0 a ×ˢ Finset.Icc 1 b) ×ˢ {2})

def otherEnd (e : Link) : Site :=
  if e.2 = 0 then east (north e.1)
  else if e.2 = 1 then north e.1 else east e.1

end Lax610153.TriangleGrid
end

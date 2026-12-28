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

abbrev Triangle := Site × Bool

def board (a b : ℤ) : Finset Site := Finset.Icc 1 a ×ˢ Finset.Icc 1 b

def vertices (t : Triangle) : Finset Site :=
  {t.1, east (north t.1), if t.2 then north t.1 else east t.1}

def anchor (a b : ℤ) (p : Site) : Site :=
  if p ∈ board a b then p else (1,1)

end Lax610153.TriangleGrid
end

-- Lax610153.GridCotree
section
noncomputable section

namespace Lax610153.GridCotree

open Lax610153.CellGrid Lax610153.TriangleGrid

variable {a b : ℤ}

def bag {α : Type} (a b : ℤ) (tag : Site → α)
    (labels : α → Finset α) (t : Triangle) : Finset α :=
  open scoped Classical in
  (vertices t).biUnion fun p => labels (tag (anchor a b p))

end Lax610153.GridCotree
end

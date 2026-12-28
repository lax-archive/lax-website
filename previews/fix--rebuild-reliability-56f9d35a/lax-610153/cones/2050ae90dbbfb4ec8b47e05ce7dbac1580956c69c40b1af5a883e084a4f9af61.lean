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

def neighbor (p q : Site) := east p = q ∨ north p = q ∨ east q = p ∨ north q = p

end Lax610153.CellGrid
end

-- Lax610153.TriangleGrid
section
noncomputable section

namespace Lax610153.TriangleGrid

open Lax610153.CellGrid

abbrev Link := Site × Fin 3

def board (a b : ℤ) : Finset Site := Finset.Icc 1 a ×ˢ Finset.Icc 1 b

/-- Links cross a diagonal, a vertical side or a horizontal side.
Only sides with two incident triangles are included. -/
def links (a b : ℤ) : Finset Link :=
  ((Finset.Icc 0 a ×ˢ Finset.Icc 0 b) ×ˢ {0}) ∪
  ((Finset.Icc 1 a ×ˢ Finset.Icc 0 b) ×ˢ {1}) ∪
  ((Finset.Icc 0 a ×ˢ Finset.Icc 1 b) ×ˢ {2})

def sideLink (p q : Site) : Link :=
  ((min p.1 q.1,min p.2 q.2), if p.1 = q.1 then 1 else 2)

/-- The link from the bottom left square to the next square on its right.
Removing this link opens the exterior cycle. -/
def seam : Link := ((1,0),1)

end Lax610153.TriangleGrid
end

-- Lax610153.GridCotree
section
noncomputable section

namespace Lax610153.GridCotree

open Lax610153.CellGrid Lax610153.TriangleGrid

structure CellTree (a b : ℤ) where
  root : Site
  prev : Site → Site
  ht : Site → ℕ
  mem : root ∈ board a b
  step : ∀ p ∈ board a b, p ≠ root →
    prev p ∈ board a b ∧ neighbor p (prev p) ∧ ht (prev p) < ht p

variable {a b : ℤ}

/-- Crossings removed from the dual graph. The seam attaches the
exterior to the tree at a single corner cell. -/
def removed (R : CellTree a b) : Finset Link :=
  insert seam (((board a b).erase R.root).image fun p => sideLink p (R.prev p))

def retained (R : CellTree a b) : Finset Link := links a b \ removed R

end Lax610153.GridCotree
end

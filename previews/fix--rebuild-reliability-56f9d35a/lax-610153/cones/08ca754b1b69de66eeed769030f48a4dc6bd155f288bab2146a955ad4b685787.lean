-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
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

-- Lax610153.GridIndex
section
noncomputable section

namespace Lax610153.GridIndex

open Lax610153.CellGrid

open scoped Classical

abbrev Color := Fin 4

def near (x y : Color) := x = y ∨ x + 1 = y ∨ y + 1 = x

def jump (x y : Color) : ℤ :=
  if x = 0 ∧ y = 1 then 1 else if x = 1 ∧ y = 0 then -1 else 0

def circulation (W : Finset Site) (c : Site → Color) : ℤ :=
  let h := fun p => jump (c p) (c (east p))
  let v := fun p => jump (c p) (c (north p))
  ∑ p ∈ W, (h p + v (east p) - h (north p) - v p)

variable {α : Type} (G : α → α → Prop) (fixed : α → Prop) (label c : α → Color)

end Lax610153.GridIndex
end

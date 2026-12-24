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

def hor (W : Finset Site) (p : Site) := ¬ (p ∈ W ↔ (p.1,p.2-1) ∈ W)

def ver (W : Finset Site) (p : Site) := ¬ (p ∈ W ↔ (p.1-1,p.2) ∈ W)

def edge (W : Finset Site) (u v : Site) :=
  (hor W u ∧ v = east u) ∨ (hor W v ∧ u = east v) ∨
  (ver W u ∧ v = north u) ∨ (ver W v ∧ u = north v)

variable {α : Type} (G : α → α → Prop) (fixed : α → Prop) (label c : α → Color)

end Lax610153.GridIndex
end

-- Lax610153.IndexTree
section
noncomputable section

namespace Lax610153.IndexTree

open Lax610153.Definitions Lax610153.Regions Lax610153.CellGrid Lax610153.GridIndex

def skeleton {ι : Type} (J : Finset ι) (Y : ι → Finset Site) (p q : Site) :=
  ∃ i ∈ J, edge (Y i) p q

end Lax610153.IndexTree
end

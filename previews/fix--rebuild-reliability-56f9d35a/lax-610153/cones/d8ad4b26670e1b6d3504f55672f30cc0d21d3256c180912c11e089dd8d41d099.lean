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

-- Lax610153.Definitions
section
namespace Lax610153.Definitions
end Lax610153.Definitions
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid
end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
noncomputable section

namespace Lax610153.GridIndex

open Lax610153.CellGrid

open scoped Classical

abbrev Color := Fin 4

variable {α : Type} (G : α → α → Prop) (fixed : α → Prop) (label c : α → Color)

end Lax610153.GridIndex
end

-- Lax610153.BoundaryTime
section
noncomputable section

namespace Lax610153.BoundaryTime

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

structure Gates where
  a : ℝ
  b : ℝ
  c : ℝ
  d : ℝ
  ab : a < b
  bc : b < c
  cd : c < d

def band (g : Gates) (x : ℝ) : Color :=
  if x < g.a then 3 else if x < g.b then 0 else if x < g.c then 1 else if x < g.d then 2 else 3

end Lax610153.BoundaryTime
end

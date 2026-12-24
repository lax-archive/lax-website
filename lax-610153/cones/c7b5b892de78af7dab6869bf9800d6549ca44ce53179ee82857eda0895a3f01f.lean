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

/-- Reachability through free vertices only. -/
def freeSteps (u v : α) :=
  Relation.ReflTransGen (fun x y => G x y ∧ ¬fixed x ∧ ¬fixed y) u v

def contact (x p : α) :=
  fixed p ∧ ∃ y, freeSteps G fixed x y ∧ G y p

/-- A direct prescribed pair or two attachments to one free component. -/
def joined (p q : α) :=
  (fixed p ∧ fixed q ∧ G p q) ∨
    ∃ x, ¬fixed x ∧ contact G fixed x p ∧ contact G fixed x q

end Lax610153.GridIndex
end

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
import Mathlib.Logic.Relation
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

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.PlaneNet
section
noncomputable section

namespace Lax610153.PlaneNet

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

open scoped Classical

abbrev Net := Site → Site → Prop

def support (H : Net) : Set Site := {p | ∃ q, H p q}

structure Drawing (H : Net) : Prop where
  sym : ∀ {p q}, H p q → H q p
  unit : ∀ {p q}, H p q → neighbor p q
  fin : (support H).Finite

def twoAt (H : Net) (p : Site) : Prop :=
  ∃ a b, a ≠ b ∧ ∀ u, H p u ↔ u = a ∨ u = b

def connected (H : Net) : Prop :=
  ∀ p ∈ support H, ∀ q ∈ support H, Relation.ReflTransGen H p q

def cycle (H : Net) : Prop :=
  Drawing H ∧ (support H).Nonempty ∧ connected H ∧ ∀ p ∈ support H, twoAt H p

end Lax610153.PlaneNet
end

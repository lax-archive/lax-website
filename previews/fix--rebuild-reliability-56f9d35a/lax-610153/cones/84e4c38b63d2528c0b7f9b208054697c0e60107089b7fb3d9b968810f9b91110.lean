-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Interval
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Order.Interval.Set.OrdConnectedComponent
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.TimeRanges
section
namespace Lax610153.TimeRanges
end Lax610153.TimeRanges
end

-- Lax610153.Walks
section
namespace Lax610153.Walks
end Lax610153.Walks
end

-- Lax610153.Traversals
section
namespace Lax610153.Traversals
end Lax610153.Traversals
end

-- Lax610153.Readings
section
namespace Lax610153.Readings
end Lax610153.Readings
end

-- Lax610153.ReturnTests
section
namespace Lax610153.ReturnTests
end Lax610153.ReturnTests
end

-- Lax610153.PhaseNames
section
namespace Lax610153.PhaseNames

open Lax610153.Traversals Lax610153.Readings Lax610153.Walks

open Lax610153.TimeRanges Lax610153.ReturnTests

open scoped Classical

variable {α : Type}

def roll (f : ℤ → α) (d : ℤ) : ℤ → α := fun i => f (d+i)

def mirror (J : α → α) (f : ℤ → α) : ℤ → α := fun i => J (f (-i))

def group (J : α → α) (f : ℤ → α) : Set (ℤ → α) :=
  {g | (∃ t, g = roll f t) ∨ ∃ t, g = roll (mirror J f) t}

noncomputable def pick (A : Set (ℤ → α)) (J : α → α) (f : ℤ → α) :=
  if existsPhase : (A ∩ group J f).Nonempty then existsPhase.choose else f

def selected (A : Set (ℤ → α)) (J : α → α) (f : ℤ → α) :=
  f ∈ A ∧ pick A J f = f

end Lax610153.PhaseNames
end

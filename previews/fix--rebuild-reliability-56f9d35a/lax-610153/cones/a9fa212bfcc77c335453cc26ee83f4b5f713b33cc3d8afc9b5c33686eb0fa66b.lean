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

-- Lax610153.Availability
section
namespace Lax610153.Availability
end Lax610153.Availability
end

-- Lax610153.Deletions
section
namespace Lax610153.Deletions
end Lax610153.Deletions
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

-- Lax610153.WindowTests
section
namespace Lax610153.WindowTests

open Lax610153.Traversals Lax610153.Readings Lax610153.TimeRanges

open Lax610153.Availability Lax610153.Deletions Lax610153.Walks

variable {α : Type} [Fintype α] {s m : ℕ}

abbrev Alphabet (s : ℕ) (α : Type) [Fintype α] :=
  Fin (Fintype.card (Fin (6*s+1) → Option α))

noncomputable def number (s : ℕ) (α : Type) [Fintype α] :=
  Fintype.equivFin (Fin (6*s+1) → Option α)

noncomputable def score (s : ℕ) (σ : ℤ → α)
    (p : Equiv.Perm (Alphabet s α)) (i : ℤ) : ℝ :=
  (p (number s α (fun d => some (σ (i+d.val-3*(s:ℤ)))))).val

end Lax610153.WindowTests
end

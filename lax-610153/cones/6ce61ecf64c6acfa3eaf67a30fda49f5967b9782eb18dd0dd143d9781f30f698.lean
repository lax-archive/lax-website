-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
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

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
end

-- Lax610153.Groups
section
namespace Lax610153.Groups
end Lax610153.Groups
end

-- Lax610153.Predecessor
section
namespace Lax610153.Predecessor
end Lax610153.Predecessor
end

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

-- Lax610153.Required
section
namespace Lax610153.Required
end Lax610153.Required
end

-- Lax610153.Availability
section
namespace Lax610153.Availability
end Lax610153.Availability
end

-- Lax610153.Deletions
section
namespace Lax610153.Deletions

open Lax610153.TimeRanges Lax610153.Walks Lax610153.Availability

open Lax610153.Extensions Lax610153.Predecessor Lax610153.Required Lax610153.Groups

open scoped Classical

variable {m s : ℕ} {α : Type} [LinearOrder α]

structure Choice (m s : ℕ) (α : Type) where
  priority : Fin m → Equiv.Perm α
  shift : Fin m → Fin s

end Lax610153.Deletions
end

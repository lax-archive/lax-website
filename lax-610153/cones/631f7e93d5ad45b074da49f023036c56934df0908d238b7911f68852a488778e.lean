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

-- Lax610153.Panels
section
namespace Lax610153.Panels
end Lax610153.Panels
end

-- Lax610153.Banks
section
namespace Lax610153.Banks
end Lax610153.Banks
end

-- Lax610153.Arms
section
namespace Lax610153.Arms
end Lax610153.Arms
end

-- Lax610153.Ports
section
namespace Lax610153.Ports
end Lax610153.Ports
end

-- Lax610153.Transfer
section
namespace Lax610153.Transfer

open Lax610153.Extensions Lax610153.Ports Lax610153.Groups Lax610153.Banks

open scoped Classical

open Lax610153.Panels Lax610153.Arms

/-- The closed hull of a finite subset of a line. Include singletons. -/
def Hull (S H : Set ℝ) : Prop :=
  S ⊆ H ∧ (H = ∅ ∨ ∃ l ∈ S, ∃ r ∈ S, l ≤ r ∧ H = Set.Icc l r)

end Lax610153.Transfer
end

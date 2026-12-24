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

-- Lax610153.Definitions
section
namespace Lax610153.Definitions
end Lax610153.Definitions
end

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

-- Lax610153.Transfer
section
namespace Lax610153.Transfer
end Lax610153.Transfer
end

-- Lax610153.Schedules
section
namespace Lax610153.Schedules
end Lax610153.Schedules
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces
end Lax610153.Pieces
end

-- Lax610153.Copies
section
namespace Lax610153.Copies

open Lax610153.Transfer Lax610153.Schedules Lax610153.Groups

open Lax610153.Extensions Lax610153.Definitions Lax610153.Pieces

def PartialMatching {α : Type} (R : α → α → Prop) : Prop :=
  (∀ x y z, R x y → R x z → y = z) ∧ (∀ x y z, R y x → R z x → y = z)

end Lax610153.Copies
end

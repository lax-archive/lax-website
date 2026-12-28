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

-- Lax610153.Ranking
section
namespace Lax610153.Ranking
end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines
end Lax610153.Spines
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
end

-- Lax610153.Mixed
section
namespace Lax610153.Mixed
end Lax610153.Mixed
end

-- Lax610153.Sectors
section
namespace Lax610153.Sectors
end Lax610153.Sectors
end

-- Lax610153.Groups
section
namespace Lax610153.Groups
end Lax610153.Groups
end

-- Lax610153.Patterns
section
namespace Lax610153.Patterns

open Lax610153.Definitions Lax610153.Ranking Lax610153.Extensions Lax610153.Sectors

open Lax610153.Groups Lax610153.Mixed

def coord (p : Point) (v : Bool) := if v then p.1 else p.2

end Lax610153.Patterns
end

-- Lax610153.Shapes
section
namespace Lax610153.Shapes
end Lax610153.Shapes
end

-- Lax610153.Sweeps
section
namespace Lax610153.Sweeps
end Lax610153.Sweeps
end

-- Lax610153.Pieces
section
namespace Lax610153.Pieces

open Lax610153.Definitions Lax610153.Spines Lax610153.Extensions

open Lax610153.Patterns Lax610153.Sweeps Lax610153.Shapes Lax610153.Sectors

def crossCut (v : Bool) (l r b t s : ℝ) : Region :=
  {z | coord z v ∈ Set.Ioo l r ∧ coord z (!v) = s ∧ s ∈ Set.Ioo b t}

end Lax610153.Pieces
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.Set.Card

-- Lax199508.GraphClasses
section
namespace Lax199508
end Lax199508

namespace Lax199508.GraphClasses
end Lax199508.GraphClasses
end

-- Lax199508.NeighborhoodComplexity
section
namespace Lax199508.NeighborhoodComplexity
end Lax199508.NeighborhoodComplexity
end

-- Lax185574.VCDimension
section
namespace Lax185574
end Lax185574

namespace Lax185574.VCDimension
end Lax185574.VCDimension
end

-- Lax185574.VCDuality
section
namespace Lax185574.VCDuality

open Lax185574.VCDimension

universe u

variable {V : Type u}

/-- `S` antidominates `X` in `G`: every vertex of `X ∖ S` has a
nonneighbor in `S`. -/
def Antidominates (G : SimpleGraph V) (S X : Set V) : Prop :=
  ∀ x ∈ X \ S, ∃ y ∈ S, ¬ G.Adj x y

end Lax185574.VCDuality
end

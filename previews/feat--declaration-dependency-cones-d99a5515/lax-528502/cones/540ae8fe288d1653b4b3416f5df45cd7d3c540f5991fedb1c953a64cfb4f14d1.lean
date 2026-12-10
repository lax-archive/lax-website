-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax528502.ContractionInput
section
namespace Lax528502.ContractionInput

open Lax228581.TwinWidth

/-- The physical input convention of the polynomial-time word RAM. -/
def tape (x : List ℕ) : List ℕ := x.length :: x

end Lax528502.ContractionInput
end

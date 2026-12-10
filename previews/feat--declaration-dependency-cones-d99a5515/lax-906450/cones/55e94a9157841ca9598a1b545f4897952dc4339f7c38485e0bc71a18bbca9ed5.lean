-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra

-- Lax906450.Partition
section
namespace Lax906450.Partition.IsPartition
end Lax906450.Partition.IsPartition

namespace Lax906450.Partition

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- The vertices left in the induced subproblem. -/
def middle (Z O : Finset V) : Finset V := (Z ∪ O)ᶜ

end Lax906450.Partition
end

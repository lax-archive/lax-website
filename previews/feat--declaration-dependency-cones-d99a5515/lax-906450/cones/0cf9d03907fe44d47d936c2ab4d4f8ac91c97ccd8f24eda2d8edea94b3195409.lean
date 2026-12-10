-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra

-- Lax906450.Partition
section
namespace Lax906450
end Lax906450

namespace Lax906450.Partition
end Lax906450.Partition

namespace Lax906450.Partition.IsPartition
end Lax906450.Partition.IsPartition
end

-- Lax906450.Deficiency
section
namespace Lax906450.Deficiency

variable {V : Type*} [Fintype V] [DecidableEq V]

def deficiency (A B : Finset V) : ℤ := (A.card : ℤ) - B.card

end Lax906450.Deficiency
end

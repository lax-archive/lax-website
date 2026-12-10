-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Data.Finset.Powerset

-- Lax869952.BlockGeometry
section
namespace Lax869952.BlockGeometry.IsBiconnectedBlock
end Lax869952.BlockGeometry.IsBiconnectedBlock

namespace Lax869952.BlockGeometry.TwoConnectedOn
end Lax869952.BlockGeometry.TwoConnectedOn

namespace Lax869952.BlockGeometry

variable {V : Type*} {G : SimpleGraph V}

def blockGraph (G : SimpleGraph V) (S : Finset V) : SimpleGraph V :=
  ((⊤ : G.Subgraph).induce (↑S : Set V)).spanningCoe

end Lax869952.BlockGeometry
end

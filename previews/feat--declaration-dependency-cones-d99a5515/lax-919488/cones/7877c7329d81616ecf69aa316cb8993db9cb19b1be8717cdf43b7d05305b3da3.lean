-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Topology.Constructions.SumProd

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax919488.FacePairings
section
namespace Lax919488
end Lax919488

namespace Lax919488.FacePairings
end Lax919488.FacePairings

namespace Lax919488.FacePairings.Diagram
end Lax919488.FacePairings.Diagram

namespace Lax919488.FacePairings.Side
end Lax919488.FacePairings.Side

namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing
end

-- Lax919488.MultigraphTwinWidth
section
namespace Lax919488.MultigraphTwinWidth.ContractionSequence
end Lax919488.MultigraphTwinWidth.ContractionSequence

namespace Lax919488.MultigraphTwinWidth

open FacePairings Lax228581.TwinWidth

noncomputable section

structure Entry where
  black : ℕ
  red : ℕ
  deriving DecidableEq

def combine (a b : Entry) : Entry :=
  if 0 < a.black ∧ 0 < b.black then ⟨1,0⟩
  else if a = ⟨0,0⟩ ∧ b = ⟨0,0⟩ then ⟨0,0⟩ else ⟨0,1⟩

end

end Lax919488.MultigraphTwinWidth
end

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
namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

end Lax919488.FacePairings
end

-- Lax919488.MultigraphTwinWidth
section
namespace Lax919488.MultigraphTwinWidth.ContractionSequence
end Lax919488.MultigraphTwinWidth.ContractionSequence

namespace Lax919488.MultigraphTwinWidth.Entry
end Lax919488.MultigraphTwinWidth.Entry

namespace Lax919488.MultigraphTwinWidth

open FacePairings Lax228581.TwinWidth

noncomputable section

def edgeMultiplicity {d : ℕ} {V E : Type} [Fintype E] (T : Diagram d V E) (u v : V) : ℕ := by
  classical
  exact (Finset.univ.filter fun e =>
    ∃ b, (T.side e b).cell = u ∧ (T.side e (!b)).cell = v).card

end

end Lax919488.MultigraphTwinWidth
end

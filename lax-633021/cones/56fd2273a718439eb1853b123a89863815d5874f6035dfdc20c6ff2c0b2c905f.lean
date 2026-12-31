-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable
end Lax633021.ComponentTable
end

-- Lax633021.CMSO
section
namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph
end Lax633021.InducedSubgraph
end

-- Lax633021.PositiveSupport
section
namespace Lax633021.PositiveSupport

open CMSO InducedSubgraph ComponentTable Lax633021.WeightedIndependentSet

def support {n : ℕ} (w : Fin n → ℕ) := Finset.univ.filter fun v => 0 < w v

end Lax633021.PositiveSupport
end

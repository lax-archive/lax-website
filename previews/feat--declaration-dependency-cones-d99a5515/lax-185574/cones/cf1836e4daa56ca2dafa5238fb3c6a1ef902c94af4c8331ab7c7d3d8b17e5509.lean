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
namespace Lax185574.VCDimension

open Lax199508.NeighborhoodComplexity

universe u

variable {V : Type u}

/-- The neighborhoods of `G` shatter `A`: every subset of `A` is the
trace `N(v) ∩ A` of some vertex `v`. -/
def Shatters (G : SimpleGraph V) (A : Finset V) : Prop :=
  ∀ B ⊆ A, ∃ v : V, ∀ a ∈ A, (G.Adj v a ↔ a ∈ B)

/-- The VC-dimension of `G`: the supremum of the sizes of the finite
vertex sets shattered by the neighborhoods. -/
noncomputable def vcDim (G : SimpleGraph V) : ℕ∞ :=
  ⨆ (A : Finset V) (_ : Shatters G A), (A.card : ℕ∞)

end Lax185574.VCDimension
end

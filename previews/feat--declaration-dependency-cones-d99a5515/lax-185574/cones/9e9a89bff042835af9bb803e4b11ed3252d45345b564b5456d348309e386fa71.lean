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

open Lax199508.GraphClasses

/-- The number of distinct neighborhood traces `N(v) ∩ A` that the
vertices of `G` leave on the vertex set `A`. -/
noncomputable def traceCount {V : Type*} (G : SimpleGraph V)
    (A : Set V) : ℕ :=
  {S : Set V | ∃ v : V, S = G.neighborSet v ∩ A}.ncard

end Lax199508.NeighborhoodComplexity
end

-- Lax185574.VCDimension
section
namespace Lax185574.VCDimension

open Lax199508.NeighborhoodComplexity

universe u

variable {V : Type u}

/-- The neighborhood complexity `π_G(k)`: the largest number of
neighborhood traces `N(v) ∩ S` on a set `S` of at most `k` vertices. -/
noncomputable def neighborhoodComplexity (G : SimpleGraph V) (k : ℕ) : ℕ :=
  sSup {m | ∃ S : Finset V, S.card ≤ k ∧ m = traceCount G (S : Set V)}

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

-- Lax185574.NeighborhoodComplexityBound
section
namespace Lax185574.NeighborhoodComplexityBound

open Lax185574.VCDimension

universe u

/-- **Neighborhood complexity bound.** A graph of VC-dimension at most `d` has
neighborhood complexity `π_G(k) ≤ (k + 1)^d`. -/
axiom neighborhoodComplexity_le {V : Type u} (G : SimpleGraph V) (d : ℕ)
    (hG : vcDim G ≤ d) (k : ℕ) : neighborhoodComplexity G k ≤ (k + 1) ^ d

end Lax185574.NeighborhoodComplexityBound
end

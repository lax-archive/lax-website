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

-- Lax185574.VCDuality
section
namespace Lax185574.VCDuality

open Lax185574.VCDimension

universe u

variable {V : Type u}

/-- `S` dominates `X` in `G`: every vertex of `X ∖ S` has a neighbor in
`S`. -/
def Dominates (G : SimpleGraph V) (S X : Set V) : Prop :=
  ∀ x ∈ X \ S, ∃ y ∈ S, G.Adj x y

/-- `S` antidominates `X` in `G`: every vertex of `X ∖ S` has a
nonneighbor in `S`. -/
def Antidominates (G : SimpleGraph V) (S X : Set V) : Prop :=
  ∀ x ∈ X \ S, ∃ y ∈ S, ¬ G.Adj x y

/-- **Bounded-VC duality.** In a finite graph of VC-dimension at most
`d`, for any two vertex sets `X` and `Y`, some set of at most `k(d)`
vertices of `Y` dominates `X`, or some set of at most `k(d)` vertices of
`X` antidominates `Y`. -/
axiom vc_duality (d : ℕ) :
    ∃ k : ℕ, ∀ (V : Type u) [Finite V] (G : SimpleGraph V), vcDim G ≤ d →
      ∀ X Y : Set V, ∃ S : Finset V, S.card ≤ k ∧
        (((S : Set V) ⊆ Y ∧ Dominates G S X) ∨
          ((S : Set V) ⊆ X ∧ Antidominates G S Y))

end Lax185574.VCDuality
end

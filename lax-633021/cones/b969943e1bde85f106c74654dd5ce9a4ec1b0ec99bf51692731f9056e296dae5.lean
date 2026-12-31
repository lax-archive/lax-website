-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation
end Lax633021.LinearRelaxation
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

end Lax633021.ComponentTable
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts
end Lax633021.WeightedCuts
end

-- Lax633021.TargetSearch
section
namespace Lax633021.TargetSearch
end Lax633021.TargetSearch
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace

open ComponentTable WeightedCuts Lax633021.LinearRelaxation Lax633021.TargetSearch

variable {n : ℕ}

abbrev Family (n : ℕ) := SetOfVertices n → Prop

abbrev Execution (n : ℕ) := Family n → SetOfVertices n → ℕ → Prop

def Summary (w : Fin n → ℕ) (δ : ℚ) (h : ℕ) : Execution n :=
  fun P S u => P S ∧ (∀ J, P J → mass w J ≤ u) ∧
    (1 - δ) ^ h * (u : ℚ) ≤ mass w S

end Lax633021.WeightedTrace
end

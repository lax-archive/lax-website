-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking
end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def offset (p t : ℝ) (positive : Bool) : ℝ := if positive then p + t else p - t

def quadrant (P : Region) (p : Point) (right up : Bool) : Prop :=
  ∃ δ : ℝ, 0 < δ ∧ ∀ x ∈ Set.Ioo 0 δ, ∀ y ∈ Set.Ioo 0 δ,
    (offset p.1 x right, offset p.2 y up) ∈ P

/-- The extra Boolean distinguishes the two incidences of a point contact. -/
def corners (P : Region) : Set (Point × Bool) :=
  {z | let q := quadrant P z.1
       let a := q true true ↔ q false false
       let b := q false true ↔ q true false
       (z.2 = false ∧ ¬ (a ↔ b)) ∨ (a ∧ b ∧ ¬ (q true true ↔ q false true))}

noncomputable def sides (P : Region) : ℕ := (corners P).ncard

end Lax610153.Regions
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid
end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.BoundaryTime
section
noncomputable section

namespace Lax610153.BoundaryTime

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

def betweenCount (D : Finset ℝ) (x y : ℝ) :=
  (D.filter fun t => min x y < t ∧ t < max x y).card

def outsideCount (D : Finset ℝ) (x y : ℝ) :=
  (D.filter fun t => t < min x y ∨ max x y < t).card

end Lax610153.BoundaryTime
end

-- Lax610153.Spines
section
namespace Lax610153.Spines
end Lax610153.Spines
end

-- Lax610153.LinkChains
section
namespace Lax610153.LinkChains
end Lax610153.LinkChains
end

-- Lax610153.Guides
section
namespace Lax610153.Guides
end Lax610153.Guides
end

-- Lax610153.GridNetwork
section
namespace Lax610153.GridNetwork
end Lax610153.GridNetwork
end

-- Lax610153.Winding
section
noncomputable section

namespace Lax610153.Winding

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.BoundaryTime

open Lax610153.Spines Lax610153.GridNetwork Lax610153.Guides Lax610153.LinkChains

def balanced (P : Region) (p q : Point) :=
  p ∈ frontier P ∧ q ∈ frontier P ∧ p ≠ q ∧
  ∃ (γ : ℝ → Point) (t : Point → ℝ) (D : Finset ℝ),
    ContinuousOn γ (Set.Icc 0 1) ∧ γ 0 = γ 1 ∧ Set.InjOn γ (Set.Ico 0 1) ∧
    γ '' Set.Icc 0 1 = frontier P ∧
    (∀ z ∈ frontier P, t z ∈ Set.Ico 0 1 ∧ γ (t z) = z) ∧
    (∀ u, u ∈ D ↔ ∃ z ∈ corners P, t z.1 = u) ∧
    sides P ≤ 16 * betweenCount D (t p) (t q) ∧ sides P ≤ 16 * outsideCount D (t p) (t q)

end Lax610153.Winding
end

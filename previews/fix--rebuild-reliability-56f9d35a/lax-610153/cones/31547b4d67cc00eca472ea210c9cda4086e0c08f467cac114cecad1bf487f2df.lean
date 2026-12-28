-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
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

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def boxSet (A : Box ℝ) : Region :=
  Set.Icc A.x.lo A.x.hi ×ˢ Set.Icc A.y.lo A.y.hi

def IsRegion (P : Region) : Prop :=
  ∃ (k : ℕ) (A : Fin k → Box ℝ), (∀ i, proper (A i)) ∧ P = ⋃ i, boxSet (A i)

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

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

def square (f g : ℤ → ℝ) (p : Site) : Box ℝ :=
  ⟨⟨f p.1, f (p.1+1)⟩, ⟨g p.2, g (p.2+1)⟩⟩

def mosaic (f g : ℤ → ℝ) (W : Finset Site) : Region :=
  ⋃ i ∈ W, boxSet (square f g i)

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.IndexTree
section
noncomputable section

namespace Lax610153.IndexTree

open Lax610153.Definitions Lax610153.Regions Lax610153.CellGrid Lax610153.GridIndex

inductive GridTree (f g : ℤ → ℝ) (U : Region → Finset Site)
    (k : ℕ) : Region → Set Region → Prop
  | leaf (P : Region) (reg : IsRegion P) (budget : sides P ≤ k)
      (grid : mosaic f g (U P) = P) : GridTree f g U k P {P}
  | split (P : Region) (children : Finset Region) (V : Region → Set Region)
      (reg : IsRegion P) (ne : children.Nonempty)
      (cover : (⋃ Q ∈ children, Q) = P)
      (apart : (children : Set Region).PairwiseDisjoint interior)
      (budget : sides P + (∑ Q ∈ children, sides Q) ≤ k)
      (grid : mosaic f g (U P) = P)
      (below : ∀ Q ∈ children, GridTree f g U k Q (V Q)) :
      GridTree f g U k P (⋃ Q ∈ children, V Q)

end Lax610153.IndexTree
end

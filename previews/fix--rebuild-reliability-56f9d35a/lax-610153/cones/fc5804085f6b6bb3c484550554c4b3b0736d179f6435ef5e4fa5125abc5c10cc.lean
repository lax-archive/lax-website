-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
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

-- Lax610153.Spines
section
namespace Lax610153.Spines

open Lax610153.Definitions Lax610153.Ranking

structure Segment where
  vertical : Bool
  lo : ℝ
  hi : ℝ
  level : ℝ
  length_pos : lo < hi

def trace (a b c : ℝ) : Region := Set.Icc a b ×ˢ {c}

def points (s : Segment) : Region :=
  if s.vertical then {s.level} ×ˢ Set.Icc s.lo s.hi else trace s.lo s.hi s.level

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.SegmentTrees
section
namespace Lax610153.SegmentTrees

open Lax610153.Definitions Lax610153.Regions Lax610153.Spines Lax610153.Ranking

inductive RegionTree (W : ℕ) : Region → Set Region → Prop
  | leaf (P : Region) (reg : IsRegion P) (budget : sides P ≤ W) : RegionTree W P {P}
  | split (P : Region) (children : Finset Region) (V : Region → Set Region)
      (reg : IsRegion P) (ne : children.Nonempty)
      (cover : (⋃ Q ∈ children, Q) = P)
      (apart : (children : Set Region).PairwiseDisjoint interior)
      (budget : sides P + (∑ Q ∈ children, sides Q) ≤ W)
      (below : ∀ Q ∈ children, RegionTree W Q (V Q)) :
      RegionTree W P (⋃ Q ∈ children, V Q)

end Lax610153.SegmentTrees
end

-- Lax610153.PartialDissection
section
namespace Lax610153.PartialDissection

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines Lax610153.SegmentTrees

open scoped Classical

/-- A reflex corner has exactly one missing local quadrant. -/
def reflexAt (P : Region) (p : Point) : Prop :=
  ∃ r u : Bool, ¬ quadrant P p r u ∧
    ∀ r' u', (r', u') ≠ (r, u) → quadrant P p r' u'

variable {ι : Type}

structure GroupState (B : Box ℝ) (S : ι → Segment) (V : Finset ι) (G : ℕ)
    (F : Finset Region) (a : ℕ) (H : Set Region) (old M : Finset Point) : Prop where
  tree : RegionTree (10^100*G^8) (boxSet B) H
  finite : H.Finite
  located : ∀ i ∈ V, ∃ P ∈ H, points (S i) ⊆ interior P
  mark : ∀ Q ∈ F, ∃ x ∈ M, x ∈ interior Q
  small : old.card ≤ a
  within : ∀ x ∈ old, x ∈ interior (boxSet B)
  leaves : ∀ P ∈ H, IsRegion P ∧ sides P ≤ 512*G^2 ∧
    {p | reflexAt P p}.ncard ≤ 2*G ∧
    (M.filter (· ∈ interior P)).card ≤ G ∧
    (∀ p ∈ interior (boxSet B), reflexAt P p → p ∈ old)

def CurrentGroups (B : Box ℝ) (S : ι → Segment) (V : Finset ι) (G : ℕ)
    (F : Finset Region) (a : ℕ) := ∃ H old M, GroupState B S V G F a H old M

end Lax610153.PartialDissection
end

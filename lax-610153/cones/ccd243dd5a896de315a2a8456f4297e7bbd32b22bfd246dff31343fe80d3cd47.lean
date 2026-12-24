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

abbrev Family (n : ℕ) := Finset (Fin n)

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Regions
section
namespace Lax610153.Regions

open Lax610153.Ranking Lax610153.Definitions

def boxSet (A : Box ℝ) : Region :=
  Set.Icc A.x.lo A.x.hi ×ˢ Set.Icc A.y.lo A.y.hi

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

-- Lax610153.Dissection
section
namespace Lax610153.Dissection
end Lax610153.Dissection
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
end Lax610153.SegmentTrees
end

-- Lax610153.Shells
section
namespace Lax610153.Shells
end Lax610153.Shells
end

-- Lax610153.PreparedShells
section
namespace Lax610153.PreparedShells
end Lax610153.PreparedShells
end

-- Lax610153.DiskCuts
section
noncomputable section

namespace Lax610153.DiskCuts

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.Spines Lax610153.Shells Lax610153.SegmentTrees

open Lax610153.PreparedShells Lax610153.Dissection

open scoped Classical

variable {n : ℕ} {R : Fin n → Box ℕ} {V : Family n} {F : Region} {Q : Fin n → Box ℝ}

def fresh (V : Family n) (Q : Fin n → Box ℝ) (P : Region) : Family n :=
  V.filter fun i => boxSet (Q i) ⊆ interior P

end Lax610153.DiskCuts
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

-- Lax610153.LinkChains
section
noncomputable section

namespace Lax610153.LinkChains

open Lax610153.Definitions

def aligned (a b : Point) := a.1 = b.1 ∨ a.2 = b.2

def axisChain (P : Region) (n : ℕ) (x : ℕ → Point) :=
  ∀ i < n, aligned (x i) (x (i+1)) ∧ Set.uIcc (x i) (x (i+1)) ⊆ P

def simpleChain (n : ℕ) (x : ℕ → Point) :=
  (∀ i < n, x i ≠ x (i+1)) ∧
  ∀ i j, i < j → j < n → ∀ p ∈ Set.uIcc (x i) (x (i+1)),
    p ∈ Set.uIcc (x j) (x (j+1)) → j = i+1 ∧ p = x j

def trace (n : ℕ) (x : ℕ → Point) : Region :=
  {p | ∃ i < n, p ∈ Set.uIcc (x i) (x (i+1))}

end Lax610153.LinkChains
end

-- Lax610153.Guides
section
noncomputable section

namespace Lax610153.Guides

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions

open Lax610153.DiskCuts Lax610153.LinkChains Lax610153.GridIndex

open scoped Classical

variable {n : ℕ}

def freePart (P : Region) (X : Family n) (Q : Fin n → Box ℝ) : Region :=
  P \ ⋃ i ∈ X, interior (boxSet (Q i))

end Lax610153.Guides
end

-- Lax610153.GridNetwork
section
noncomputable section

namespace Lax610153.GridNetwork

open Lax610153.Definitions Lax610153.Regions Lax610153.CellGrid

open Lax610153.GridIndex Lax610153.Spines Lax610153.LinkChains

open scoped Classical

def sparse {ι : Type} (S : ι → Segment) (T : Finset ι) (A : Region) :=
  (T.filter fun i => (A ∩ points (S i)).Nonempty).card ≤ 1

end Lax610153.GridNetwork
end

-- Lax610153.Shortcuts
section
namespace Lax610153.Shortcuts
end Lax610153.Shortcuts
end

-- Lax610153.Detours
section
noncomputable section

namespace Lax610153.Detours

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.LinkChains Lax610153.Shortcuts

open scoped Classical

def arc (p q : Point) (m : ℕ) (K : Region) : Prop :=
  ∃ l ≤ m, ∃ x, axisChain Set.univ l x ∧ simpleChain l x ∧ x 0 = p ∧ x l = q ∧
    insert p (trace l x) = K

variable {n : ℕ} (V : Family n) (Q : Fin n → Box ℝ)

end Lax610153.Detours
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

-- Lax610153.ShortSeparatingPath
section
namespace Lax610153.ShortSeparatingPath

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines Lax610153.LinkChains Lax610153.Guides

open Lax610153.Winding Lax610153.Detours Lax610153.GridNetwork Lax610153.DiskCuts

open scoped Classical

/-- The internal shells are the grouped shells strictly inside the disk.
The three sections are arcs with the indicated bounds, and their exact
union is itself a simple arc. -/
def HasPath {n : ℕ} (P : Region) (X : Family n) (Q : Fin n → Box ℝ)
    (S : Fin n → Segment) (T : Family n) (k : ℕ) : Prop :=
  ∃ p q, balanced P p q ∧
    ((∃ K, K ⊆ freePart P X Q ∧ arc p q 10 K) ∨
      ∃ a b A K D, arc p a 4 A ∧ arc b q 4 D ∧
        A ⊆ freePart P X Q ∧ D ⊆ freePart P X Q ∧
        (∀ i ∈ fresh X Q P, Disjoint A (boxSet (Q i)) ∧ Disjoint D (boxSet (Q i))) ∧
        K ⊆ P ∧
        (∀ i ∈ X \ fresh X Q P, ∀ z ∈ K ∩ boxSet (Q i), z = a ∨ z = b) ∧
        (∃ m ≤ (k+3)^2+1, ∃ x, axisChain P m x ∧ simpleChain m x ∧
          x 0 = a ∧ x m = b ∧ K = insert a (LinkChains.trace m x) ∧
          ∀ i < m, sparse S T (Set.uIcc (x i) (x (i+1)))) ∧
        arc p q ((k+3)^2+1+8) ((A ∪ K) ∪ D))

end Lax610153.ShortSeparatingPath
end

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
namespace Lax610153.BoundaryTime
end Lax610153.BoundaryTime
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

-- Lax610153.LinkChains
section
noncomputable section

namespace Lax610153.LinkChains

open Lax610153.Definitions

def aligned (a b : Point) := a.1 = b.1 ∨ a.2 = b.2

def axisChain (P : Region) (n : ℕ) (x : ℕ → Point) :=
  ∀ i < n, aligned (x i) (x (i+1)) ∧ Set.uIcc (x i) (x (i+1)) ⊆ P

def reaches (P : Region) (m : ℕ) (a b : Point) :=
  ∃ n ≤ m, ∃ x, axisChain P n x ∧ x 0 = a ∧ x n = b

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

def marked (P : Region) (V : Family n) (Q : Fin n → Box ℝ) : Region :=
  frontier P ∪ ⋃ i ∈ V \ fresh V Q P, boxSet (Q i)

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

def boundedWalk {ι : Type} (S : ι → Segment) (T : Finset ι) (P A : Region)
    (n : ℕ) (x : ℕ → Point) :=
  axisChain P n x ∧
  (∀ i < n, sparse S T (Set.uIcc (x i) (x (i+1))) ∧
    Disjoint (Set.uIcc (x i) (x (i+1)) \ {x i,x (i+1)}) A) ∧
  ∀ i, 0 < i → i < n → x i ∉ A

end Lax610153.GridNetwork
end

-- Lax610153.Winding
section
noncomputable section

namespace Lax610153.Winding

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.BoundaryTime

open Lax610153.Spines Lax610153.GridNetwork Lax610153.Guides Lax610153.LinkChains

def middle {n : ℕ} (P : Region) (V X : Family n) (Q : Fin n → Box ℝ)
    (S : Fin n → Segment) (T : Family n) (k : ℕ) (p q : Point) :=
  let M := freePart P X Q ∩ marked P V Q
  ∃ m ≤ (k+3)^2+1, ∃ x, boundedWalk S T P (marked P V Q) m x ∧ x 0 ≠ x m ∧
    x 0 ∈ M ∧ x m ∈ M ∧ reaches M 4 p (x 0) ∧ reaches M 4 q (x m) ∧
    ¬ reaches (freePart P X Q) 10 p q

end Lax610153.Winding
end

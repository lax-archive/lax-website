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

-- Lax610153.Dissection
section
namespace Lax610153.Dissection
end Lax610153.Dissection
end

-- Lax610153.Spines
section
namespace Lax610153.Spines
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

def marked (P : Region) (V : Family n) (Q : Fin n → Box ℝ) : Region :=
  frontier P ∪ ⋃ i ∈ V \ fresh V Q P, boxSet (Q i)

end Lax610153.Guides
end

-- Lax610153.Shortcuts
section
noncomputable section

namespace Lax610153.Shortcuts

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.LinkChains

open scoped Classical

variable {n : ℕ} (A : Family n) (Q : Fin n → Box ℝ)

def related (p q : Point) : Prop :=
  p = q ∨ ∃ i ∈ A, p ∈ boxSet (Q i) ∧ q ∈ boxSet (Q i)

def hull (S : Region) : Region := {p | ∃ q ∈ S, related A Q p q}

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

-- Lax610153.Drawing
section
noncomputable section

namespace Lax610153.Drawing

open Lax610153.Definitions Lax610153.Ranking Lax610153.Regions Lax610153.DiskCuts

open Lax610153.Guides Lax610153.Detours Lax610153.Shortcuts Lax610153.Shells

open scoped Classical

variable {n : ℕ}

structure Draw (P : Region) (V X : Family n) (Q : Fin n → Box ℝ)
    (U D : Family n) (p q : Point) (m : ℕ) (Z K : Region) : Prop where
  path : arc p q m K
  inside : K ⊆ P
  near : K ⊆ hull (fresh V Q P) Q Z
  marks : ∀ z ∈ K, z ∈ marked P V Q → z ∈ Z
  left : ∀ z ∈ K, related (fresh V Q P) Q p z → z = p
  right : ∀ z ∈ K, related (fresh V Q P) Q q z → z = q
  safe : ∀ i ∈ X \ (U \ D), Disjoint K (interior (boxSet (Q i)))
  hit : ∀ i ∈ U, (K ∩ boxSet (Q i)).Nonempty

end Lax610153.Drawing
end

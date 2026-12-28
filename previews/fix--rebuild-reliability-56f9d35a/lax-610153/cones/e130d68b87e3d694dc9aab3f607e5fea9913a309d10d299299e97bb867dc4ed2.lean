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

-- Lax610153.LinkChains
section
namespace Lax610153.LinkChains
end Lax610153.LinkChains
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

def tight (p q : Point) : Prop :=
  ¬related A Q p q ∧
  (∀ z ∈ Set.uIcc p q, related A Q p z → z = p) ∧
  (∀ z ∈ Set.uIcc p q, related A Q q z → z = q) ∧
  (∀ i ∈ A, p ∉ interior (boxSet (Q i)) ∧ q ∉ interior (boxSet (Q i)))

def sourceLink (l : ℕ) (x : ℕ → Point) (p q : Point) :=
  ∃ i < l, Set.uIcc p q ⊆ Set.uIcc (x i) (x (i+1))

/-- The set Z records the straight portions, before connecting their
ends on the perimeters of the shortcut shells. -/
inductive Runs (l : ℕ) (x : ℕ → Point) : ℕ → Point → Point → Region → Prop
  | last {p q : Point} (link : sourceLink l x p q) (ends : tight A Q p q) :
      Runs l x 1 p q (Set.uIcc p q)
  | step {p q r s : Point} {m : ℕ} {Z : Region}
      (link : sourceLink l x p q) (ends : tight A Q p q) (jump : related A Q q r)
      (rest : Runs l x m r s Z)
      (only : ∀ z ∈ Set.uIcc p q, ∀ w ∈ Z, related A Q z w → z = q ∧ w = r) :
      Runs l x (m+1) p s (Set.uIcc p q ∪ Z)

end Lax610153.Shortcuts
end

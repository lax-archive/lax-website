-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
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

-- Lax610153.PlanarBags
section
namespace Lax610153.PlanarBags

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

open Lax610153.Spines

/-- Two different tiles are adjacent when they share an axis-parallel
segment of positive length. -/
def tileGraph (V : Finset Region) : SimpleGraph ↥V where
  Adj R Q := R ≠ Q ∧ ∃ e : Segment, points e ⊆ R.val ∩ Q.val
  symm := ⟨by
    rintro R Q ⟨ne,e,sub⟩
    exact ⟨ne.symm,e,fun p hp => ⟨(sub hp).2,(sub hp).1⟩⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

/-- A tree decomposition records edge coverage and connected bag occurrences.
The bag assigned to a graph vertex is specified separately. -/
structure RimTreeDecomposition {N V : Type*} (G : SimpleGraph V) (T : SimpleGraph N)
    (bag : N → Finset V) : Prop where
  tree : T.IsTree
  connected : ∀ v, (T.induce {n | v ∈ bag n}).Preconnected
  covered : ∀ ⦃v w⦄, G.Adj v w → ∃ n, v ∈ bag n ∧ w ∈ bag n

/-- The bounded-depth planar decomposition needed for tiled boxes.
The number of cells in a grid description is unrestricted. -/
def TileBags : Prop :=
  ∀ (B : Box ℝ) (V : Finset Region), proper B → (⋃ T ∈ V, T) = boxSet B →
    (V : Set Region).PairwiseDisjoint interior →
    (∀ T ∈ V, IsRegion T ∧ IsConnected (interior T)) →
    ∀ (D : SimpleGraph ↥V) (root : ↥V) (d : ℕ), D ≤ tileGraph V → D.IsTree →
      (∀ x, ∃ p : D.Walk root x, p.IsPath ∧ p.length ≤ d) →
      ∃ (N : Type) (T : SimpleGraph N) (bag : N → Finset ↥V),
        Finite N ∧ RimTreeDecomposition (tileGraph V) T bag ∧
        (∀ a, ∃ z, a ∈ bag z) ∧ ∀ z, (bag z).card ≤ 3*(d+1)

end Lax610153.PlanarBags
end

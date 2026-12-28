-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.Real.Sqrt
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

end Lax610153.PlanarBags
end

-- Lax610153.TileGroups
section
namespace Lax610153.TileGroups

open Lax610153.Definitions Lax610153.PlanarBags

open scoped Classical

/-- Every edge between different groups has at least one endpoint in D. -/
def Separated (V : Finset Region) (r : ℕ) : Prop :=
  ∃ D : Finset ↥V, ∃ groups : Finset (Finset ↥V),
    (D.card : ℝ) ≤ 48 * (V.card : ℝ) / √(r : ℝ) ∧
    groups.biUnion id = Finset.univ ∧
    (groups : Set (Finset ↥V)).PairwiseDisjoint id ∧
    (∀ A ∈ groups, A.Nonempty ∧ A.card ≤ r ∧
      ((tileGraph V).induce (A : Set ↥V)).Connected ∧
      ∀ ⦃a b⦄, a ∈ A → b ∉ A → (tileGraph V).Adj a b → a ∈ D ∨ b ∈ D) ∧
    groups.card ≤ V.card

end Lax610153.TileGroups
end

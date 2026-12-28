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
import Mathlib.Logic.Relation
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

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.Spines
section
namespace Lax610153.Spines

open Lax610153.Definitions Lax610153.Ranking

def openBox (B : Box ℝ) : Region :=
  Set.Ioo B.x.lo B.x.hi ×ˢ Set.Ioo B.y.lo B.y.hi

variable {ι : Type}

end Lax610153.Spines
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Extensions
section
namespace Lax610153.Extensions
end Lax610153.Extensions
end

-- Lax610153.Tiling
section
namespace Lax610153.Tiling

open Lax610153.Definitions Lax610153.Ranking Lax610153.Spines

open Lax610153.Regions Lax610153.Extensions

def Through (W : Region) (p : Point) : Prop :=
  (∃ l r : ℝ, l < p.1 ∧ p.1 < r ∧ ∀ x ∈ Set.Ioo l r, (x, p.2) ∈ W) ∨
  (∃ l r : ℝ, l < p.2 ∧ p.2 < r ∧ ∀ y ∈ Set.Ioo l r, (p.1, y) ∈ W)

def NoEnds (B : Box ℝ) (W : Region) : Prop :=
  ∀ p ∈ openBox B, p ∈ W → Through W p

end Lax610153.Tiling
end

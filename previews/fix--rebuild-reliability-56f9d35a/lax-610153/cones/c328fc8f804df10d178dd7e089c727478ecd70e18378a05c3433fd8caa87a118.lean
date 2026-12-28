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
import Mathlib.Order.Interval.Set.Disjoint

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

def occupied (touch : Bool) (B : Box ℚ) : Region :=
  if touch then Set.Ioo (B.x.lo : ℝ) B.x.hi ×ˢ Set.Ioo (B.y.lo : ℝ) B.y.hi
  else Set.Icc (B.x.lo : ℝ) B.x.hi ×ˢ Set.Icc (B.y.lo : ℝ) B.y.hi

variable {n : ℕ}

def Independent (touch : Bool) (R : Fin n → Box ℚ) (S : Family n) : Prop :=
  (S : Set (Fin n)).PairwiseDisjoint (fun i => occupied touch (R i))

end Lax610153.Definitions
end

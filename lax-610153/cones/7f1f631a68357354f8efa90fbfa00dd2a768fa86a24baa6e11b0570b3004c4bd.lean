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

def separatedBy {α : Type*} (before : α → α → Prop) (A B : Box α) : Prop :=
  before A.x.hi B.x.lo ∨ before B.x.hi A.x.lo ∨
  before A.y.hi B.y.lo ∨ before B.y.hi A.y.lo

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

variable {n : ℕ}

def graph (B : Fin n → Box ℕ) : SimpleGraph (Fin n) where
  Adj i j := i ≠ j ∧ ¬ separatedBy (· < ·) (B i) (B j)
  symm := ⟨by
    intro i j h
    refine ⟨h.1.symm, fun h' => h.2 ?_⟩
    rcases h' with h' | h' | h' | h'
    · exact Or.inr (Or.inl h')
    · exact Or.inl h'
    · exact Or.inr (Or.inr (Or.inr h'))
    · exact Or.inr (Or.inr (Or.inl h'))⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax610153.Definitions
end

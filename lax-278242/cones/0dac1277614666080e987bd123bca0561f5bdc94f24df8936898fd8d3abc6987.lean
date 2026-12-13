-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card

-- Lax278242.Graphs
section
namespace Lax278242.Graphs
end Lax278242.Graphs
end

-- Lax278242.Separators
section
namespace Lax278242.Separators

open Lax278242.Graphs

variable {V : Type} (G : SimpleGraph V)

def Sides (A L R : Set V) : Prop :=
  L ∪ R = A ∧ ∀ x ∈ A, ∀ y ∈ A, G.Adj x y →
    (x ∈ L ∧ y ∈ L) ∨ (x ∈ R ∧ y ∈ R)

def Balanced (U : Set V) (k : ℕ) : Prop :=
  ∀ A ⊆ U, ∀ S ⊆ A, 15*k ≤ S.ncard →
    ∃ L R, Sides G A L R ∧ (L ∩ R).ncard ≤ k ∧
      3 * (S \ L).ncard ≤ 2 * S.ncard ∧ 3 * (S \ R).ncard ≤ 2 * S.ncard

end Lax278242.Separators
end

-- Lax278242.Boundary
section
namespace Lax278242.Boundary

open Lax278242.Graphs Lax278242.Separators

axiom extendMarks {V : Type} [Finite V] {G : SimpleGraph V} {t : ℕ}
    {A W : Set V} (bal : Balanced G A t) (ht : 0 < t) (wa : W ⊆ A) :
    ∃ P : Set V, W ⊆ P ∧ P ⊆ A ∧ P.ncard ≤ 2*W.ncard ∧
      ∀ x ∈ A \ P, ∃ K L : Set V, x ∈ K ∧ K ⊆ A \ P ∧ L ⊆ P ∧ L.ncard ≤ 15*t ∧
        ∀ i ∈ K, ∀ j ∈ A, G.Adj i j → j ∈ K ∪ L

end Lax278242.Boundary
end

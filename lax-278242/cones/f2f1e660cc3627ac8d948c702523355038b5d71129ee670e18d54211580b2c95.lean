-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card

-- Lax278242.Graphs
section
namespace Lax278242.Graphs

variable {V : Type} (G : SimpleGraph V)

/-- Reachability inside an induced subgraph. -/
def Link (A : Set V) (x y : V) : Prop :=
  x ∈ A ∧ y ∈ A ∧ ∀ P : V → Prop, P x →
    (∀ u ∈ A, ∀ v ∈ A, G.Adj u v → P u → P v) → P y

def ConnectedIn (A : Set V) : Prop :=
  ∀ x ∈ A, ∀ y ∈ A, Link G A x y

/-- A natural-valued layer coordinate. -/
def Layering (f : V → ℕ) : Prop :=
  ∀ ⦃x y⦄, G.Adj x y → f x ≤ f y + 1

end Lax278242.Graphs
end

-- Lax278242.Separators
section
namespace Lax278242.Separators
end Lax278242.Separators
end

-- Lax278242.Transversal
section
namespace Lax278242.Transversal

open Lax278242.Graphs Lax278242.Separators

variable {V : Type} (G : SimpleGraph V)

def Family (A : Set V) (F : Set (Set V)) : Prop :=
  (∀ X ∈ F, X ⊆ A ∧ ConnectedIn G X) ∧ ∀ X ∈ F, ∀ Y ∈ F, (X ∩ Y).Nonempty

def Layered (f : V → ℕ) (k : ℕ) : Prop :=
  Layering G f ∧ ∀ F, Family G Set.univ F → ∃ T : Set V,
    (∀ i, {x | x ∈ T ∧ f x = i}.ncard ≤ k) ∧ ∀ X ∈ F, (X ∩ T).Nonempty

end Lax278242.Transversal
end

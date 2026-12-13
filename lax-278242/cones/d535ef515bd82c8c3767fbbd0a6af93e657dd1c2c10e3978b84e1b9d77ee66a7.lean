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

end Lax278242.Graphs
end

-- Lax278242.Separators
section
namespace Lax278242.Separators

open Lax278242.Graphs

variable {V : Type} (G : SimpleGraph V)

def Levels (A : Set V) (d : V → ℕ) (w D : ℕ) : Prop :=
  (∀ ⦃x y⦄, x ∈ A → y ∈ A → G.Adj x y → d x ≤ d y + 1) ∧
  (∀ x ∈ A, ∀ y ∈ A, ∀ z ∈ A, G.Adj x y → G.Adj x z →
    d x = d y + 1 → d x = d z + 1 →
    Link G {v | v ∈ A ∧ d v = d y} y z) ∧
  ∀ C ⊆ A, ConnectedIn G C → ∀ b : ℕ, (∀ x ∈ C, b ≤ d x) →
    ∀ t : ℕ, {x | x ∈ C ∧ d x ≤ b+t}.ncard ≤ w * D^t

end Lax278242.Separators
end

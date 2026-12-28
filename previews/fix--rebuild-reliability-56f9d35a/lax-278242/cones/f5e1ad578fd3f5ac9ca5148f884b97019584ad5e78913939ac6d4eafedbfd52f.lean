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

def Steps (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i < u → G.Adj (v i) (v (i+1))

def Inside (A : Set V) (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i ≤ u → v i ∈ A

end Lax278242.Graphs
end

-- Lax278242.Closure
section
namespace Lax278242.Closure

open Lax278242.Graphs

axiom closureBounds {V : Type} [Finite V] (G : SimpleGraph V) {A S : Set V} (sa : S ⊆ A) :
    ∃ C : Set V, S ⊆ C ∧ C ⊆ A ∧ C.ncard ≤ 7*S.ncard ∧
      (∀ (v : ℕ → V) (l u : ℕ), l ≤ u → u ≤ l+7 → Steps G v l u →
        Inside A v l u → v l ∈ C → v u ∈ C → Link G C (v l) (v u)) ∧
      (∀ K L : Set V, (∀ x ∈ K, ∀ y ∈ A, G.Adj x y → y ∈ K ∪ L) →
        (C ∩ K).ncard ≤ 7*(S ∩ K).ncard + 12*L.ncard) ∧
      (∀ h : V → ℕ, (∀ ⦃x y⦄, x ∈ A → y ∈ A → G.Adj x y → h x ≤ h y + 1) →
        (∀ x ∈ S, h x = 0) → ∀ x ∈ C, ∀ b : ℕ, S.ncard ≤ 2^b → 2*h x ≤ 15+b*7)

end Lax278242.Closure
end

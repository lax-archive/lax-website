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

def Parts (A : Set V) (p : V → Set V) (w : ℕ) : Prop :=
  ∀ x ∈ A, x ∈ p x ∧ p x ⊆ A ∧ (p x).ncard ≤ w ∧
    ConnectedIn G (p x) ∧ ∀ y ∈ p x, p y = p x

def Steps (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i < u → G.Adj (v i) (v (i+1))

def Inside (A : Set V) (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i ≤ u → v i ∈ A

def Clean (p : V → Set V) (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i j, l ≤ i → i < j → j ≤ u → p (v i) ≠ p (v j)

def Blocking (A : Set V) (p : V → Set V) (b : ℕ) : Prop :=
  ∀ v : ℕ → V, ∀ l u, Steps G v l u → Inside A v l u → Clean p v l u → u ≤ l + b

def DegreeAtMost (D : ℕ) : Prop :=
  ∀ x, {y | G.Adj x y}.ncard ≤ D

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

def Thin (A : Set V) (k : ℕ) : Prop :=
  ∀ F, Family G A F → ∃ T : Set V, T ⊆ A ∧ T.ncard ≤ k ∧ ∀ X ∈ F, (X ∩ T).Nonempty

end Lax278242.Transversal
end

-- Lax278242.Pairs
section
namespace Lax278242.Pairs

open Lax278242.Graphs Lax278242.Transversal

axiom twoBlocking {V : Type} [Finite V] {G : SimpleGraph V} {A : Set V} {t D : ℕ}
    (ht : 0 < t) (hd : 0 < D) (deg : DegreeAtMost G D) (thin : Thin G A t) :
    ∃ p, Parts G A p (1350*t*D^2) ∧ Blocking G A p 2

end Lax278242.Pairs
end

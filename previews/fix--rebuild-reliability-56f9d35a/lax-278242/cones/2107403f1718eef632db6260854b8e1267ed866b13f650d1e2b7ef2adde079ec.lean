-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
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

def HasBlocking (b w : ℕ) : Prop :=
  ∃ p : V → Set V, Parts G Set.univ p w ∧ Blocking G Set.univ p b

def DegreeAtMost (D : ℕ) : Prop :=
  ∀ x, {y | G.Adj x y}.ncard ≤ D

/-- A natural-valued layer coordinate. -/
def Layering (f : V → ℕ) : Prop :=
  ∀ ⦃x y⦄, G.Adj x y → f x ≤ f y + 1

end Lax278242.Graphs
end

-- Lax278242.Treewidth
section
namespace Lax278242.Treewidth

open Lax278242.Graphs

def LayeredTreewidth {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ (f : V → ℕ) (I : Type) (_ : Finite I) (T : SimpleGraph I) (B : I → Set V),
    Layering G f ∧ T.IsTree ∧
    (∀ x, (T.induce {i | x ∈ B i}).Connected) ∧
    (∀ x y, G.Adj x y → ∃ i, x ∈ B i ∧ y ∈ B i) ∧
    ∀ i j, {x | x ∈ B i ∧ f x = j}.ncard ≤ k

axiom treewidthSix {V : Type} [Finite V] {G : SimpleGraph V} {k Δ : ℕ}
    (hk : 0 < k) (hd : 0 < Δ) (deg : DegreeAtMost G Δ)
    (ltw : LayeredTreewidth G k) : HasBlocking G 6
      (500 * 6300^3 * (3072*k*Nat.clog 2 (2*k*Δ))^4 * Δ^2 * (Δ+1)^24)

end Lax278242.Treewidth
end

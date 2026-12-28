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

end Lax278242.Graphs
end

-- Lax278242.Lower
section
namespace Lax278242.Lower

open Lax278242.Graphs

def Child (i j : ℕ) := j = 2*i+1 ∨ j = 2*i+2

def binary (n : ℕ) : SimpleGraph (Fin n) where
  Adj x y := Child x.val y.val ∨ Child y.val x.val
  symm := ⟨fun _ _ h => h.symm⟩
  loopless := ⟨fun i h => by unfold Child at h; omega⟩

axiom obstruction (m : ℕ) :
    let T := binary (2^(m+1)-1)
    T.IsTree ∧ DegreeAtMost T 3 ∧ ¬HasBlocking T 1 m

end Lax278242.Lower
end

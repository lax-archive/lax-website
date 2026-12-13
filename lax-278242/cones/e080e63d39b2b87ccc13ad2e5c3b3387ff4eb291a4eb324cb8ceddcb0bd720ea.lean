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

def Steps (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i < u → G.Adj (v i) (v (i+1))

def Inside (A : Set V) (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i, l ≤ i → i ≤ u → v i ∈ A

def Clean (p : V → Set V) (v : ℕ → V) (l u : ℕ) : Prop :=
  ∀ i j, l ≤ i → i < j → j ≤ u → p (v i) ≠ p (v j)

def Blocking (A : Set V) (p : V → Set V) (b : ℕ) : Prop :=
  ∀ v : ℕ → V, ∀ l u, Steps G v l u → Inside A v l u → Clean p v l u → u ≤ l + b

end Lax278242.Graphs
end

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

/-- A natural-valued layer coordinate. -/
def Layering (f : V → ℕ) : Prop :=
  ∀ ⦃x y⦄, G.Adj x y → f x ≤ f y + 1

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

-- Lax278242.BandLemma
section
namespace Lax278242.BandLemma

open Lax278242.Graphs Lax278242.Separators

axiom inBand {V : Type} [Finite V] {G : SimpleGraph V} {A : Set V}
    {t Δ a b : ℕ} {g : V → ℕ} (ht : 0 < t) (hd : 0 < Δ)
    (deg : DegreeAtMost G Δ) (lay : Layering G g) (bal : Balanced G A t)
    (num : 16*(21000*t*((Δ+1)^4)^2)*(Δ+1)^4 ≤ 2^b) (ba : 15+b*7 ≤ 2*a) :
    ∃ p, Parts G A p (16*(21000*t*((Δ+1)^4)^2)*(Δ+1)^4) ∧ Blocking G A p 6 ∧
      ∀ x ∈ A, (∀ y ∈ p x, g y ≤ 2*a) ∨
        ((p x).ncard ≤ 21000*t*((Δ+1)^4)^2 ∧ ∀ y ∈ p x, 0 < g y)

end Lax278242.BandLemma
end

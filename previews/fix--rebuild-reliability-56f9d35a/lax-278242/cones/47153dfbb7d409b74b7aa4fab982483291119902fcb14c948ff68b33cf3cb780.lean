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

def DegreeAtMost (D : ℕ) : Prop :=
  ∀ x, {y | G.Adj x y}.ncard ≤ D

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

def Levels (A : Set V) (d : V → ℕ) (w D : ℕ) : Prop :=
  (∀ ⦃x y⦄, x ∈ A → y ∈ A → G.Adj x y → d x ≤ d y + 1) ∧
  (∀ x ∈ A, ∀ y ∈ A, ∀ z ∈ A, G.Adj x y → G.Adj x z →
    d x = d y + 1 → d x = d z + 1 →
    Link G {v | v ∈ A ∧ d v = d y} y z) ∧
  ∀ C ⊆ A, ConnectedIn G C → ∀ b : ℕ, (∀ x ∈ C, b ≤ d x) →
    ∀ t : ℕ, {x | x ∈ C ∧ d x ≤ b+t}.ncard ≤ w * D^t

axiom detached {V : Type} [Finite V] {G : SimpleGraph V} {U : Set V}
    {k Δ : ℕ} (hk : 0 < k) (hd : 0 < Δ)
    (deg : DegreeAtMost G Δ) (sep : Balanced G U k) :
    ∃ d : V → ℕ, Levels G U d (90*k*Δ) (15*Δ)

end Lax278242.Separators
end

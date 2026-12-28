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

-- Lax278242.Sphere
section
namespace Lax278242.Sphere

open Lax278242.Graphs

variable {W E F : Type}

/-- Adjacency from the permitted indices in a family of unordered edges. -/
def graph (edge : E → Set W) (allowed : Set E) : SimpleGraph W where
  Adj x y := x ≠ y ∧ ∃ e ∈ allowed, x ∈ edge e ∧ y ∈ edge e
  symm := ⟨by
    rintro x y ⟨n,e,a,b,c⟩
    exact ⟨Ne.symm n,e,a,c,b⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

def dual (edge : E → Set W) (face : F → Set W) (e : E) :=
  {i | edge e ⊆ face i}

def star (face : F → Set W) (x : W) := {i | x ∈ face i}

structure Triangulation (W E F : Type) [Finite W] [Finite E] [Finite F] where
  edge : E → Set W
  face : F → Set W
  distinctEdges : Function.Injective edge
  distinctFaces : Function.Injective face
  vertex : Nonempty W
  pairs : ∀ e, (edge e).ncard = 2
  triples : ∀ i, (face i).ncard = 3
  sides : ∀ i x y, x ∈ face i → y ∈ face i → x ≠ y → ∃ e, edge e = {x,y}
  two : ∀ e, (dual edge face e).ncard = 2
  incident : ∀ x, (star face x).Nonempty
  around : ∀ x (omitEdge : Set E), omitEdge.ncard ≤ 1 →
    ConnectedIn (graph (dual edge face) {e | x ∈ edge e ∧ e ∉ omitEdge}) (star face x)
  connected : ConnectedIn (graph edge Set.univ) Set.univ
  euler : Nat.card E + 2 = Nat.card W + Nat.card F

def Planar {V : Type} (G : SimpleGraph V) : Prop :=
  ∃ (W E F : Type) (_ : Finite W) (_ : Finite E) (_ : Finite F)
    (T : Triangulation W E F) (ι : V → W),
    Function.Injective ι ∧ ∀ x y, G.Adj x y → (graph T.edge Set.univ).Adj (ι x) (ι y)

end Lax278242.Sphere
end

-- Lax278242.LowerBound
section
namespace Lax278242.LowerBound

open Lax278242.Graphs

axiom lower (m : ℕ) :
    ∃ (V : Type) (_ : Finite V) (G : SimpleGraph V),
      Sphere.Planar G ∧ DegreeAtMost G 3 ∧ ¬ HasBlocking G 1 m

end Lax278242.LowerBound
end

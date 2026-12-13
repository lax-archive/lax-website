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

-- Lax278242.Planar
section
namespace Lax278242.Planar

open Lax278242.Sphere Lax278242.Transversal

axiom layeredThree {V : Type} [Finite V] {G : SimpleGraph V}
    (plane : Sphere.Planar G) : ∃ f, Layered G f 3

end Lax278242.Planar
end

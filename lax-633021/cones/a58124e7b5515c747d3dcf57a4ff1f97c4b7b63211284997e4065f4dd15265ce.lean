-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Set.Card

-- Lax633021.CMSO
section
namespace Lax633021.CMSO

/-- The indices count the individual and set variables in scope. -/
inductive Formula : ℕ → ℕ → Type
  | equal {n k} (x y : Fin n) : Formula n k
  | vertex {n k} (x : Fin n) : Formula n k
  | incident {n k} (x e : Fin n) : Formula n k
  | mem {n k} (x : Fin n) (X : Fin k) : Formula n k
  | count {n k} (X : Fin k) (m : ℕ) (i : Fin (m + 1)) : Formula n k
  | neg {n k} (φ : Formula n k) : Formula n k
  | conj {n k} (φ ψ : Formula n k) : Formula n k
  | ex {n k} (φ : Formula (n + 1) k) : Formula n k
  | exSet {n k} (φ : Formula n (k + 1)) : Formula n k

abbrev Sentence := Formula 0 0

variable {V : Type} (G : SimpleGraph V)

abbrev Element := V ⊕ ↥G.edgeSet

def incidence : Element G → Element G → Prop
  | .inl v, .inr e => v ∈ e.val
  | _, _ => False

/-- A quantifier binds variable 0. A counting atom stores the modulus minus 1. -/
def eval {n k : ℕ} (φ : Formula n k) (x : Fin n → Element G)
    (X : Fin k → Set (Element G)) : Prop :=
  match φ with
  | .equal i j => x i = x j
  | .vertex i => ∃ v : V, x i = Sum.inl v
  | .incident i j => incidence G (x i) (x j)
  | .mem i j => x i ∈ X j
  | .count j m i => (X j).ncard % (m + 1) = i.val
  | .neg ψ => ¬ eval ψ x X
  | .conj ψ χ => eval ψ x X ∧ eval χ x X
  | .ex ψ => ∃ v, eval ψ (Fin.cons v x) X
  | .exSet ψ => ∃ S, eval ψ x (Fin.cons S X)

def Models (φ : Sentence) : Prop := eval G φ Fin.elim0 Fin.elim0

end Lax633021.CMSO
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

def boundary (P : Piece b) := P.graph.comap P.label

def link (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    P.V ⊕ W → P.V ⊕ W → Prop
  | .inl x, .inl y => P.graph.Adj x y
  | .inr x, .inr y => H.Adj x y
  | .inl x, .inr y | .inr y, .inl x => ∃ i, P.label i = x ∧ edges i y

def extend (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    SimpleGraph (P.V ⊕ W) where
  Adj := link P H edges
  symm := ⟨fun
    | .inl _, .inl _, a => SimpleGraph.Adj.symm a
    | .inr _, .inr _, a => SimpleGraph.Adj.symm a
    | .inl _, .inr _, a | .inr _, .inl _, a => a⟩
  loopless := ⟨fun
    | .inl x => P.graph.loopless.irrefl x
    | .inr x => H.loopless.irrefl x⟩

def Equivalent (φ : Sentence) (P K : Piece b) : Prop :=
  boundary P = boundary K ∧ ∀ {W : Type} [Finite W] (H : SimpleGraph W)
    (edges : Fin b → W → Prop), Models (extend P H edges) φ ↔ Models (extend K H edges) φ

axiom representatives (B : ℕ) (φ : Sentence) (family : ∀ b, Piece b → Prop) :
    ∃ c : ℕ, ∀ b ≤ B, ∀ P, family b P →
      ∃ K, family b K ∧ Nat.card K.V ≤ c ∧ Equivalent φ P K

end Lax633021.BoundaryPieces
end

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

def crossing (L R : Side b) : L.V ⊕ R.V → L.V ⊕ R.V → Prop
  | .inl u, .inl e => L.incident u e
  | .inr u, .inr e => R.incident u e
  | .inl u, .inr e => ∃ i, L.mark u i ∧ R.mark e i
  | .inr _, .inl _ => False

structure Split (L R : Side b) {V : Type} (G : SimpleGraph V) where
  place : L.V ⊕ R.V ≃ Element G
  vertices : ∀ x, (∃ v, place x = Sum.inl v) ↔ Sum.elim L.vertex R.vertex x
  incidences : ∀ x y, incidence G (place x) (place y) ↔ crossing L R x y

def Substitute (φ : Sentence) (L K : Side b) : Prop :=
  ∀ (R : Side b) {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W),
    Split L R G → Split K R H → (Models G φ ↔ Models H φ)

axiom small (b : ℕ) (φ : Sentence) (family : Side b → Prop) :
    ∃ c : ℕ, ∀ L, family L → ∃ K, family K ∧ Nat.card K.V ≤ c ∧ Substitute φ L K

end Lax633021.InterfaceTypes
end

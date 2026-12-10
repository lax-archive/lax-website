-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

def Presentation.Step {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v w : V) : Prop :=
  ∃ d, S.edge v d (.inl w)

def Presentation.Reachable {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v : V) : Prop :=
  ∃ r, (r ∈ S.initial ∨ r ∈ S.root) ∧ Relation.ReflTransGen S.Step r v

structure SetSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)
  reachable : ∀ v, graph.Reachable v

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

end Lax369799.RankedSystems
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems

structure TransitionSystem (P : Type) where
  size : ℕ
  initial : Fin size
  edge : Fin size → Fin size → Prop
  valuation : Fin size → Set P
  reachable : ∀ v, Relation.ReflTransGen edge initial v

abbrev TransitionSystem.Vertex {P : Type} (S : TransitionSystem P) := Fin S.size

end Lax369799.TransitionSystems
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

noncomputable def decode {P : Type} (S : System (TransitionAlphabet P) 0) :
    TransitionSystem P where
  size := S.val.size
  initial := Classical.choose S.property.1
  edge := fun v w => ∃ d, S.val.graph.edge v d (.inl w)
  valuation := fun v => (S.val.graph.label v).2
  reachable := by
    intro v
    obtain ⟨r, hr, hp⟩ := S.val.reachable v
    have hi := Classical.choose_spec S.property.1
    rcases hr with hr | hr
    · rw [hi] at hr
      have he : r = Classical.choose S.property.1 := hr
      subst r
      exact hp
    · rw [S.property.2.1] at hr
      exact False.elim hr

def Isomorphic {P : Type} (S T : TransitionSystem P) : Prop :=
  ∃ e : S.Vertex ≃ T.Vertex, e S.initial = T.initial ∧
    (∀ v, S.valuation v = T.valuation (e v)) ∧
    ∀ v w, S.edge v w ↔ T.edge (e v) (e w)

end Lax369799.TransitionEncoding
end

-- Lax369799.DirectionReindexing
section
namespace Lax369799.DirectionReindexing

open RankedSystems TransitionEncoding

structure Reindexing {P : Type} (S : System (TransitionAlphabet P) 0) where
  arity : S.val.Vertex → ℕ
  map : ∀ v, Fin (arity v) → Fin (S.val.graph.label v).1
  surjective : ∀ v, Function.Surjective (map v)

structure Realizes {P : Type} (S : System (TransitionAlphabet P) 0) (R : Reindexing S)
    (T : System (TransitionAlphabet P) 0) where
  vertex : T.val.Vertex ≃ S.val.Vertex
  label : ∀ v, T.val.graph.label v = ⟨R.arity (vertex v), (S.val.graph.label (vertex v)).2⟩
  initial : ∀ v, T.val.graph.initial v ↔ S.val.graph.initial (vertex v)
  edge : ∀ v d t, T.val.graph.edge v d t ↔
    ∃ i : Fin (R.arity (vertex v)), d = i.val ∧
      S.val.graph.edge (vertex v) (R.map (vertex v) i).val (Sum.map vertex id t)

axiom decode_isomorphic {P : Type} {S T : System (TransitionAlphabet P) 0}
    (R : Reindexing S) (h : Realizes S R T) : Isomorphic (decode T) (decode S)

end Lax369799.DirectionReindexing
end

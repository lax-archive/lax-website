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
end Lax369799.TransitionSystems

namespace Lax369799.TransitionSystems.TransitionSystem
end Lax369799.TransitionSystems.TransitionSystem
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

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

def graph {P : Type} (S : System (TransitionAlphabet P) 0) (R : Reindexing S) :
    Presentation (TransitionAlphabet P) 0 S.val.Vertex where
  label := fun v => ⟨R.arity v, (S.val.graph.label v).2⟩
  initial := S.val.graph.initial
  root := ∅
  edge := fun v d t => ∃ i : Fin (R.arity v), d = i.val ∧ S.val.graph.edge v (R.map v i).val t
  direction_valid := by rintro v d t ⟨i, rfl, _⟩; exact i.isLt

structure Realizes {P : Type} (S : System (TransitionAlphabet P) 0) (R : Reindexing S)
    (T : System (TransitionAlphabet P) 0) where
  vertex : T.val.Vertex ≃ S.val.Vertex
  label : ∀ v, T.val.graph.label v = ⟨R.arity (vertex v), (S.val.graph.label (vertex v)).2⟩
  initial : ∀ v, T.val.graph.initial v ↔ S.val.graph.initial (vertex v)
  edge : ∀ v d t, T.val.graph.edge v d t ↔
    ∃ i : Fin (R.arity (vertex v)), d = i.val ∧
      S.val.graph.edge (vertex v) (R.map (vertex v) i).val (Sum.map vertex id t)

/-- Canonical realization, retaining exactly the original vertex type. -/
def system {P : Type} (S : System (TransitionAlphabet P) 0) (R : Reindexing S) :
    System (TransitionAlphabet P) 0 := by
  let G := graph S R
  have hstep {v w : S.val.Vertex} (h : S.val.graph.Step v w) : G.Step v w := by
    obtain ⟨d, hd⟩ := h
    let i : Fin (S.val.graph.label v).1 := ⟨d, S.val.graph.direction_valid _ _ _ hd⟩
    obtain ⟨j, hj⟩ := R.surjective v i
    exact ⟨j.val, j, rfl, by simpa only [hj] using hd⟩
  have hreach (v : S.val.Vertex) : G.Reachable v := by
    obtain ⟨a, ha, hp⟩ := S.val.reachable v
    have hi : S.val.graph.initial a := ha.elim id (fun h => by rw [S.property.2.1] at h; exact h.elim)
    refine ⟨a, Or.inl hi, ?_⟩
    induction hp with
    | refl => exact .refl
    | @tail y z hp hyz ih => exact ih.tail (hstep hyz)
  let U : SetSystem (TransitionAlphabet P) 0 := ⟨S.val.size, G, hreach⟩
  have hdet : U.Deterministic := by
    refine ⟨S.property.1, rfl, ?_⟩
    intro v d hd
    let i : Fin (R.arity v) := ⟨d, hd⟩
    obtain ⟨t, ht, hu⟩ := S.property.2.2 v (R.map v i).val (R.map v i).isLt
    refine ⟨t, ⟨i, rfl, ht⟩, ?_⟩
    rintro t' ⟨j, hj, ht'⟩
    have hji : j = i := Fin.ext hj.symm
    subst j
    exact hu t' ht'
  exact ⟨U, hdet⟩

/-- Its realization map is the identity on vertices. -/
def realizes {P : Type} (S : System (TransitionAlphabet P) 0) (R : Reindexing S) :
    Realizes S R (system S R) where
  vertex := Equiv.refl _
  label := fun _ => rfl
  initial := fun _ => Iff.rfl
  edge := by intro v d t; cases t <;> exact Iff.rfl

end Lax369799.DirectionReindexing
end

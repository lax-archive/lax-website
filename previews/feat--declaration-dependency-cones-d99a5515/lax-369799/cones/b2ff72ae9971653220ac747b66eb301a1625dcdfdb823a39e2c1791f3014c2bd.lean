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

def atomic {A : RankedSet} {n : ℕ} (a : A n) : SetSystem A n where
  size := 1
  graph := {
    label := fun _ => ⟨n, a⟩
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ i : Fin n, d = i.val ∧ t = Sum.inr i
    direction_valid := by rintro _ _ _ ⟨i, rfl, rfl⟩; exact i.isLt }
  reachable := fun v => ⟨v, Or.inl (Set.mem_univ v), .refl⟩

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution

namespace Lax369799.Flattening

open RankedSystems

abbrev WithHole (A : RankedSet) (k : ℕ) : RankedSet := fun n => A n ⊕ PLift (k = n)

end Lax369799.Flattening
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras

namespace Lax369799.SetAlgebras.SetAlgebra
end Lax369799.SetAlgebras.SetAlgebra

namespace Lax369799.SetAlgebras.SetAlgebraMorphism
end Lax369799.SetAlgebras.SetAlgebraMorphism
end

-- Lax369799.SyntacticOrder
section
namespace Lax369799.SyntacticOrder
end Lax369799.SyntacticOrder

namespace Lax369799.SyntacticOrder.SyntacticAlgebra
end Lax369799.SyntacticOrder.SyntacticAlgebra
end

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty
end Lax369799.AutomatonProperty
end

-- Lax369799.ExtremalContexts
section
namespace Lax369799.ExtremalContexts

open RankedSystems Flattening SetAlgebras AutomatonProperty

structure Boundary (k : ℕ) where
  root : Prop
  loops : Set (Fin k)

/-- The root piece has index zero; direction i uses piece i+1. -/
def normalPresentation {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : Presentation (WithHole A k) 0 (Fin (k + 2)) where
  label := Fin.cases ⟨k, Sum.inr ⟨rfl⟩⟩ (fun i => ⟨1, Sum.inl (m i)⟩)
  initial := ∅
  root := fun v => v = (0 : Fin (k + 1)).succ ∨ (v = 0 ∧ B.root)
  edge := fun v d t => Fin.cases
    ((∃ i : Fin k, d = i.val ∧ t = .inl i.succ.succ) ∨
      (∃ i : Fin k, i ∈ B.loops ∧ d = i.val ∧ t = .inl 0))
    (fun _ => d = 0 ∧ t = .inl 0) v
  direction_valid := by
    intro v d t
    refine Fin.cases ?_ (fun i => ?_) v
    · rintro (⟨i, rfl, _⟩ | ⟨i, _, rfl, _⟩) <;> exact i.isLt
    · rintro ⟨rfl, _⟩; exact Nat.zero_lt_one

/-- Unary component U_i, with the retained loop directions at its a-vertex. -/
def component {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) (i : Fin k) : SetSystem A 1 where
  size := k + 1
  graph := {
    label := Fin.cases ⟨k, a⟩ (fun j => ⟨1, m j.succ⟩)
    initial := {0}
    root := ∅
    edge := fun v d t => Fin.cases
      ((∃ j : Fin k, d = j.val ∧ t = .inl j.succ) ∨
        (∃ j : Fin k, j ∈ B.loops ∧ d = j.val ∧ t = .inl 0) ∨
        (d = i.val ∧ t = .inr 0))
      (fun _ => d = 0 ∧ t = .inl 0) v
    direction_valid := by
      intro v d t
      refine Fin.cases ?_ (fun j => ?_) v
      · rintro (⟨j, rfl, _⟩ | ⟨j, _, rfl, _⟩ | ⟨rfl, _⟩)
        · exact j.isLt
        · exact j.isLt
        · exact i.isLt
      · rintro ⟨rfl, _⟩; exact Nat.zero_lt_one }
  reachable := by
    intro v
    refine ⟨0, Or.inl rfl, ?_⟩
    refine Fin.cases Relation.ReflTransGen.refl (fun j => ?_) v
    exact Relation.ReflTransGen.refl.tail ⟨j.val, Or.inl ⟨j, rfl, rfl⟩⟩

/-- The outer presentation uses only unary labels. -/
def deltaPattern {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : SetSystem (SetSystem A) k where
  size := k + 1
  graph := {
    label := Fin.cases ⟨1, atomic (m 0)⟩ (fun i => ⟨1, component B m a i⟩)
    initial := fun v => v ≠ 0
    root := fun v => v = 0 ∨ B.root
    edge := fun v d t => d = 0 ∧ Fin.cases
      (∃ i : Fin k, t = .inl i.succ)
      (fun i => t = .inr i) v
    direction_valid := by
      rintro v d t ⟨rfl, _⟩
      refine Fin.cases Nat.zero_lt_one (fun _ => Nat.zero_lt_one) v }
  reachable := by
    intro v
    refine ⟨v, ?_, .refl⟩
    refine Fin.cases (Or.inr (Or.inl rfl)) (fun i => Or.inl (Fin.succ_ne_zero i)) v

end Lax369799.ExtremalContexts
end

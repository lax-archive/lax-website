-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

abbrev RankedMap (A B : RankedSet) := ∀ n, A n → B n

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
namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution

namespace Lax369799.Flattening

open RankedSystems

abbrev WithHole (A : RankedSet) (k : ℕ) : RankedSet := fun n => A n ⊕ PLift (k = n)

def IsHole {A : RankedSet} {k : ℕ} (a : Symbol (WithHole A k)) : Prop :=
  ∃ h, a.2 = Sum.inr h

structure SetContext (A : RankedSet) (k n : ℕ) where
  system : SetSystem (WithHole A k) n
  one_hole : ∃! v, IsHole (system.graph.label v)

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

def normalSystem {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : SetSystem (WithHole A k) 0 where
  size := k + 2
  graph := normalPresentation B m
  reachable := by
    let G := normalPresentation B m
    have h1 : G.Reachable (0 : Fin (k + 1)).succ :=
      ⟨_, Or.inr (Or.inl rfl), .refl⟩
    have h0 : G.Reachable 0 := by
      obtain ⟨r, hr, hp⟩ := h1
      exact ⟨r, hr, hp.tail ⟨0, rfl, rfl⟩⟩
    intro v
    refine Fin.cases h0 (fun i => ?_) v
    refine Fin.cases h1 (fun j => ?_) i
    obtain ⟨r, hr, hp⟩ := h0
    exact ⟨r, hr, hp.tail ⟨j.val, Or.inl ⟨j, rfl, rfl⟩⟩⟩

def normalContext {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : SetContext A k 0 where
  system := normalSystem B m
  one_hole := by
    change ∃! v : Fin (k + 2), IsHole ((normalPresentation B m).label v)
    refine ⟨0, ⟨⟨rfl⟩, rfl⟩, ?_⟩
    intro v
    refine Fin.cases (fun _ => rfl) (fun i h => ?_) v
    obtain ⟨h, he⟩ := h
    cases he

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

abbrev Data (A : RankedSet) (k : ℕ) := Boundary k × (Fin (k + 1) → A 1)

end Lax369799.ExtremalContexts
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers
end Lax369799.PresentationCovers

namespace Lax369799.PresentationCovers.Cover
end Lax369799.PresentationCovers.Cover
end

-- Lax369799.ContextDecomposition
section
namespace Lax369799.ContextDecomposition
end Lax369799.ContextDecomposition

namespace Lax369799.ContextDecomposition.Boundary
end Lax369799.ContextDecomposition.Boundary

namespace Lax369799.ContextDecomposition.piece
end Lax369799.ContextDecomposition.piece

namespace Lax369799.ContextDecomposition.recomposePresentation
end Lax369799.ContextDecomposition.recomposePresentation
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation

namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

def ofSetSystem {A : RankedSet} {n : ℕ} (S : SetSystem A n) : FiniteSystem A n :=
  ⟨S.size, S.graph⟩

/-- Turn all initial vertices into roots without deleting vertices. -/
def plant {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) : FiniteSystem A n where
  size := S.size
  graph := { S.graph with initial := ∅, root := S.graph.root ∪ S.graph.initial }

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : FiniteSystem A n) : FiniteSystem B n where
  size := S.size
  graph := {
    label := fun v => ⟨(S.graph.label v).1, f _ (S.graph.label v).2⟩
    initial := S.graph.initial
    root := S.graph.root
    edge := S.graph.edge
    direction_valid := S.graph.direction_valid }

end Lax369799.FinitePresentations
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts.substitution
end Lax369799.FiniteContexts.substitution

namespace Lax369799.FiniteContexts

open RankedSystems FinitePresentations

open Flattening (WithHole IsHole)

structure Context (A : RankedSet) (k n : ℕ) where
  system : FiniteSystem (WithHole A k) n
  one_hole : ∃! v, IsHole (system.graph.label v)

end Lax369799.FiniteContexts
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder
end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra

namespace Lax369799.FiniteSyntacticAlgebra.Algebra
end Lax369799.FiniteSyntacticAlgebra.Algebra
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.FiniteMorphisms
section
namespace Lax369799.FiniteMorphisms
end Lax369799.FiniteMorphisms

namespace Lax369799.FiniteMorphisms.Morphism
end Lax369799.FiniteMorphisms.Morphism
end

-- Lax369799.FiniteOrderedAlgebra
section
namespace Lax369799.FiniteOrderedAlgebra
end Lax369799.FiniteOrderedAlgebra
end

-- Lax369799.FiniteDecomposition
section
namespace Lax369799.FiniteDecomposition
end Lax369799.FiniteDecomposition

namespace Lax369799.FiniteDecomposition.piece
end Lax369799.FiniteDecomposition.piece
end

-- Lax369799.FiniteNormalForms
section
namespace Lax369799.FiniteNormalForms

open RankedSystems (RankedSet Presentation)

open Flattening (WithHole IsHole)

open FinitePresentations FiniteContexts FiniteDecomposition FiniteSyntacticAlgebra

def normalContext {A : RankedSet} {k : ℕ} (B : ExtremalContexts.Boundary k)
    (m : Fin (k + 1) → A 1) : Context A k 0 :=
  ⟨ofSetSystem (ExtremalContexts.normalContext B m).system,
    (ExtremalContexts.normalContext B m).one_hole⟩

end Lax369799.FiniteNormalForms
end

-- Lax369799.FiniteExtremal
section
namespace Lax369799.FiniteExtremal

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteSyntacticAlgebra

open ExtremalContexts (Data)

open FiniteNormalForms (normalContext)

def deltaPattern {A : RankedSet} {k : ℕ} (B : ExtremalContexts.Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : FiniteSystem (FiniteSystem A) k :=
  relabel (fun _ => ofSetSystem) (ofSetSystem (ExtremalContexts.deltaPattern B m a))

end Lax369799.FiniteExtremal
end

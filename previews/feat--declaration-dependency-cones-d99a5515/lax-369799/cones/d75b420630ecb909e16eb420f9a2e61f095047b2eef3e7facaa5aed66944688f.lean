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

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation

namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

abbrev FiniteSystem.Vertex {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) := Fin S.size

def ofSetSystem {A : RankedSet} {n : ℕ} (S : SetSystem A n) : FiniteSystem A n :=
  ⟨S.size, S.graph⟩

def atomic {A : RankedSet} {n : ℕ} (a : A n) : FiniteSystem A n :=
  ofSetSystem (RankedSystems.atomic a)

def reindex {A : RankedSet} {n : ℕ} {V W : Type}
    (G : Presentation A n V) (e : V ≃ W) : Presentation A n W where
  label := fun w => G.label (e.symm w)
  initial := fun w => G.initial (e.symm w)
  root := fun w => G.root (e.symm w)
  edge := fun w d t => G.edge (e.symm w) d (Sum.map e.symm id t)
  direction_valid := fun _ d _ h => G.direction_valid _ d _ h

noncomputable def enumerate {A : RankedSet} {n : ℕ} {V : Type} [Fintype V]
    (G : Presentation A n V) : FiniteSystem A n :=
  ⟨Fintype.card V, reindex G (Fintype.equivFin V)⟩

/-- Turn all initial vertices into roots without deleting vertices. -/
def plant {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) : FiniteSystem A n where
  size := S.size
  graph := { S.graph with initial := ∅, root := S.graph.root ∪ S.graph.initial }

/-- A two-component pattern for disjoint union. -/
def binary {A : RankedSet} {n : ℕ} (a b : A n) : FiniteSystem A n where
  size := 2
  graph := {
    label := Fin.cases ⟨n, a⟩ (fun _ => ⟨n, b⟩)
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ i : Fin n, d = i.val ∧ t = .inr i
    direction_valid := by
      rintro v d t ⟨i, rfl, _⟩
      exact Fin.cases i.isLt (fun _ => i.isLt) v }

abbrev Inner {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) (v : V) := (P.label v).2

/-- A vertex of a flattened presentation retains its outer and inner positions. -/
abbrev FlattenedVertex {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) := (v : V) × (Inner P v).Vertex

def flattenPresentation {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) :
    Presentation A n (FlattenedVertex P) where
  label := fun v => (Inner P v.1).graph.label v.2
  initial := fun v => P.initial v.1 ∧ (Inner P v.1).graph.initial v.2
  root := fun v => (Inner P v.1).graph.root v.2 ∨
    (P.root v.1 ∧ (Inner P v.1).graph.initial v.2)
  edge := fun v d t =>
    (∃ w, (Inner P v.1).graph.edge v.2 d (.inl w) ∧ t = .inl ⟨v.1, w⟩) ∨
    (∃ i : Fin (P.label v.1).1, (Inner P v.1).graph.edge v.2 d (.inr i) ∧
      ((∃ w : (v : V) × (Inner P v).Vertex,
        P.edge v.1 i.val (.inl w.1) ∧ (Inner P w.1).graph.initial w.2 ∧ t = .inl w) ∨
       (∃ j, P.edge v.1 i.val (.inr j) ∧ t = .inr j)))
  direction_valid := by
    intro v d t h
    rcases h with ⟨w, hw, _⟩ | ⟨i, hi, _⟩
    · exact (Inner P v.1).graph.direction_valid _ d _ hw
    · exact (Inner P v.1).graph.direction_valid _ d _ hi

noncomputable def flatten {A : RankedSet} {n : ℕ}
    (S : FiniteSystem (FiniteSystem A) n) : FiniteSystem A n :=
  enumerate (flattenPresentation S.graph)

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : FiniteSystem A n) : FiniteSystem B n where
  size := S.size
  graph := {
    label := fun v => ⟨(S.graph.label v).1, f _ (S.graph.label v).2⟩
    initial := S.graph.initial
    root := S.graph.root
    edge := S.graph.edge
    direction_valid := S.graph.direction_valid }

structure PresentationIso {A : RankedSet} {n : ℕ} {V W : Type}
    (G : Presentation A n V) (H : Presentation A n W) where
  vertex : V ≃ W
  label : ∀ v, H.label (vertex v) = G.label v
  initial : ∀ v, H.initial (vertex v) ↔ G.initial v
  root : ∀ v, H.root (vertex v) ↔ G.root v
  edge : ∀ v d t, H.edge (vertex v) d (Sum.map vertex id t) ↔ G.edge v d t

def Isomorphic {A : RankedSet} {n : ℕ} (S T : FiniteSystem A n) : Prop :=
  Nonempty (PresentationIso S.graph T.graph)

end Lax369799.FinitePresentations
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts
end Lax369799.FiniteContexts

namespace Lax369799.FiniteContexts.Context
end Lax369799.FiniteContexts.Context

namespace Lax369799.FiniteContexts.substitution
end Lax369799.FiniteContexts.substitution
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder
end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra

open RankedSystems (RankedSet)

open FinitePresentations FiniteContextualOrder

structure Algebra (A : RankedSet) where
  eval : ∀ n, FiniteSystem A n → A n
  unit : ∀ n (a : A n), eval n (atomic a) = a
  associative : ∀ n (S : FiniteSystem (FiniteSystem A) n),
    eval n (relabel eval S) = eval n (flatten S)
  isomorphic : ∀ n (S T : FiniteSystem A n), Isomorphic S T → eval n S = eval n T

def sumValue {A : RankedSet} (E : Algebra A) {n : ℕ} (a b : A n) : A n :=
  E.eval n (binary a b)

end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.ClosedUnaryLift
section
namespace Lax369799.ClosedUnaryLift

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def system {A : RankedSet} (initial : Bool) (c : A 0) : FiniteSystem A 1 where
  size := 1
  graph := {
    label := fun _ => ⟨0, c⟩
    initial := fun _ => initial = true
    root := ∅
    edge := fun _ _ _ => False
    direction_valid := fun _ _ _ h => False.elim h }

def value {A : RankedSet} (E : Algebra A) (initial : Bool) (c : A 0) : A 1 :=
  E.eval 1 (system initial c)

end Lax369799.ClosedUnaryLift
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

-- Lax369799.UnarySystems
section
namespace Lax369799.UnarySystems
end Lax369799.UnarySystems
end

-- Lax369799.DeterministicElements
section
namespace Lax369799.DeterministicElements
end Lax369799.DeterministicElements
end

-- Lax369799.ExtremalContexts
section
namespace Lax369799.ExtremalContexts

open RankedSystems Flattening SetAlgebras AutomatonProperty

structure Boundary (k : ℕ) where
  root : Prop
  loops : Set (Fin k)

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
end Lax369799.FiniteNormalForms
end

-- Lax369799.FiniteExtremal
section
namespace Lax369799.FiniteExtremal
end Lax369799.FiniteExtremal
end

-- Lax369799.SplitExtremal
section
namespace Lax369799.SplitExtremal
end Lax369799.SplitExtremal
end

-- Lax369799.UnaryTestContexts
section
namespace Lax369799.UnaryTestContexts

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra FiniteContextualOrder FiniteAcceptance

open ExtremalContexts (Data)

noncomputable def data {A : RankedSet} (E : Algebra A) (root : Prop) (t : A 1) (c : A 0) : Data A 1 :=
  (⟨root, ∅⟩, fun i => sumValue E (E.eval 1 (plant (atomic t)))
    (ClosedUnaryLift.value E (i == 1) c))

end Lax369799.UnaryTestContexts
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Monotone.Basic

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
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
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

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata.FiniteBranch
end Lax369799.UnfoldAutomata.FiniteBranch

namespace Lax369799.UnfoldAutomata.InfiniteBranch
end Lax369799.UnfoldAutomata.InfiniteBranch

namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

namespace Lax369799.UnfoldAutomata.Run
end Lax369799.UnfoldAutomata.Run

namespace Lax369799.UnfoldAutomata.UnfoldAutomaton
end Lax369799.UnfoldAutomata.UnfoldAutomaton

namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

structure WordCondition (unary nullary : ℕ) where
  states : ℕ
  initial : Fin states
  step : Fin states → (Fin unary ⊕ Fin nullary) → Fin states
  priority : Fin states → ℕ
  final : Set (Fin states)

def WordCondition.run {u z : ℕ} (D : WordCondition u z) (w : ℕ → Fin u) : ℕ → Fin D.states
  | 0 => D.initial
  | n + 1 => D.step (D.run w n) (.inl (w n))

def WordCondition.AcceptsInfinite {u z : ℕ} (D : WordCondition u z)
    (w : ℕ → Fin u) : Prop :=
  ∃ c, Even c ∧ (∀ N, ∃ n, N ≤ n ∧ D.priority (D.run w n) = c) ∧
    ∀ b, b < c → ∃ N, ∀ n, N ≤ n → D.priority (D.run w n) ≠ b

def WordCondition.AcceptsFinite {u z : ℕ} (D : WordCondition u z)
    (w : List (Fin u)) (a : Fin z) : Prop :=
  D.step (w.foldl (fun q b => D.step q (.inl b)) D.initial) (.inr a) ∈ D.final

end Lax369799.UnfoldAutomata
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization
end Lax369799.OmegaDeterminization

namespace Lax369799.OmegaDeterminization.Buchi
end Lax369799.OmegaDeterminization.Buchi
end

-- Lax369799.InfiniteRamsey
section
namespace Lax369799
end Lax369799

namespace Lax369799.InfiniteRamsey
end Lax369799.InfiniteRamsey
end

-- Lax369799.WordFactorization
section
namespace Lax369799.WordFactorization
end Lax369799.WordFactorization
end

-- Lax369799.OmegaProducts
section
namespace Lax369799.OmegaProducts
end Lax369799.OmegaProducts
end

-- Lax369799.SemigroupFactorization
section
namespace Lax369799.SemigroupFactorization
end Lax369799.SemigroupFactorization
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

end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords.chain
end Lax369799.FiniteBranchWords.chain

namespace Lax369799.FiniteBranchWords.machine
end Lax369799.FiniteBranchWords.machine

namespace Lax369799.FiniteBranchWords

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def application {A : RankedSet} (b : A 1) (a : A 0) : FiniteSystem A 0 where
  size := 2
  graph := {
    label := Fin.cases ⟨1, b⟩ (fun _ => ⟨0, a⟩)
    initial := {0}
    root := ∅
    edge := fun v d t => v = 0 ∧ d = 0 ∧ t = .inl 1
    direction_valid := by rintro v d t ⟨rfl, rfl, _⟩; exact Nat.zero_lt_one }

def act {A : RankedSet} (E : Algebra A) (b : A 1) (a : A 0) : A 0 :=
  E.eval 0 (application b a)

def value {A : RankedSet} (E : Algebra A) (w : List (A 1)) (a : A 0) : A 0 :=
  w.foldr (act E) a

end Lax369799.FiniteBranchWords
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def application {A : RankedSet} {n : ℕ} (b : A 1) (a : A n) : FiniteSystem A n where
  size := 2
  graph := {
    label := Fin.cases ⟨1, b⟩ (fun _ => ⟨n, a⟩)
    initial := {0}
    root := ∅
    edge := fun v d t =>
      (v = 0 ∧ d = 0 ∧ t = .inl 1) ∨
      (v = 1 ∧ ∃ j : Fin n, d = j.val ∧ t = .inr j)
    direction_valid := by
      rintro v d t (⟨rfl, rfl, _⟩ | ⟨rfl, j, rfl, _⟩)
      · exact Nat.zero_lt_one
      · exact j.isLt }

def act {A : RankedSet} (E : Algebra A) {n : ℕ} (b : A 1) (a : A n) : A n :=
  E.eval n (application b a)

def product {A : RankedSet} (E : Algebra A) (a b : A 1) : A 1 := act E a b

end Lax369799.UnaryComposition
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra UnaryComposition

def block {A : RankedSet} (E : Algebra A) (w : ℕ → A 1) (i j : ℕ) : A 1 :=
  ((List.range' (i + 1) (j - i - 1)).map w).foldl (product E) (w i)

def lasso {A : RankedSet} (a e : A 1) : FiniteSystem A 0 where
  size := 2
  graph := {
    label := Fin.cases ⟨1, a⟩ (fun _ => ⟨1, e⟩)
    initial := {0}
    root := ∅
    edge := fun _ d t => d = 0 ∧ t = .inl 1
    direction_valid := by
      rintro v d t ⟨rfl, _⟩
      exact Fin.cases Nat.zero_lt_one (fun _ => Nat.zero_lt_one) v }

end Lax369799.UnaryFactorization
end

-- Lax369799.AlgebraicOmegaWords
section
namespace Lax369799.AlgebraicOmegaWords

open RankedSystems (RankedSet)

open FiniteSyntacticAlgebra UnaryComposition UnaryFactorization UnfoldAutomata

def Accepts {A : RankedSet} (E : Algebra A) (F : Set (A 0)) (w : ℕ → A 1) : Prop :=
  ∃ (a e : A 1) (cut : ℕ → ℕ), E.eval 0 (lasso a e) ∈ F ∧
    product E e e = e ∧ product E a e = a ∧ StrictMono cut ∧ 0 < cut 0 ∧
    block E w 0 (cut 0) = a ∧ ∀ i, block E w (cut i) (cut (i + 1)) = e

end Lax369799.AlgebraicOmegaWords
end

-- Lax369799.CombinedWordCondition
section
namespace Lax369799.CombinedWordCondition
end Lax369799.CombinedWordCondition
end

-- Lax369799.AlgebraicBranchCondition
section
namespace Lax369799.AlgebraicBranchCondition
end Lax369799.AlgebraicBranchCondition
end

-- Lax369799.QuantitativeDeterminization
section
namespace Lax369799.QuantitativeDeterminization

def safraBound (n : ℕ) : ℕ := (2^(n+1))^((n+2)^n)

def stateBound (n : ℕ) : ℕ := safraBound n * (safraBound n)^(safraBound n)

def priorityBound (n : ℕ) : ℕ := 2*safraBound n

open UnfoldAutomata OmegaDeterminization

end Lax369799.QuantitativeDeterminization
end

-- Lax369799.QuantitativeWordConditions
section
namespace Lax369799.QuantitativeWordConditions

def buchiBound (u : ℕ) : ℕ := 4*(u+1)^3

def stateBound (u z : ℕ) : ℕ :=
  QuantitativeDeterminization.stateBound (buchiBound u) * (z^z+z+1)

def priorityBound (u : ℕ) : ℕ :=
  QuantitativeDeterminization.priorityBound (buchiBound u)

open UnfoldAutomata

axiom exists_condition {A : RankedSystems.RankedSet} (E : FiniteSyntacticAlgebra.Algebra A)
    (F : Set (A 0)) [Fintype (A 1)] [Fintype (A 0)]
    (u z : ℕ) (hu : Fintype.card (A 1) ≤ u) (hz : Fintype.card (A 0) ≤ z) :
    ∃ D : WordCondition (Fintype.card (A 1)) (Fintype.card (A 0)),
      (∀ w a,D.AcceptsFinite w a ↔ FiniteBranchWords.value E
        (w.map (Fintype.equivFin (A 1)).symm) ((Fintype.equivFin (A 0)).symm a) ∈ F) ∧
      (∀ w,D.AcceptsInfinite w ↔ AlgebraicOmegaWords.Accepts E F
        (fun n => (Fintype.equivFin (A 1)).symm (w n))) ∧
      D.states ≤ stateBound u z ∧ (∀ q,D.priority q ≤ priorityBound u)

end Lax369799.QuantitativeWordConditions
end

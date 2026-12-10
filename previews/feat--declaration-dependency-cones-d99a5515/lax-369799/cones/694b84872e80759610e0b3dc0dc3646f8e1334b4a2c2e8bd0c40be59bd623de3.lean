-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite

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

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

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
namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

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

structure UnfoldAutomaton (A : RankedSet) where
  unary : ℕ
  nullary : ℕ
  transition : ∀ n, A (n + 1) → Set (Fin (n + 1) → Fin unary)
  leafTransition : A 0 → Set (Fin nullary)
  condition : WordCondition unary nullary

abbrev Rank {A : RankedSet} {n : ℕ} (S : System A n) (v : S.val.Vertex) :=
  (S.val.graph.label v).1

structure Run {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) where
  edgeType : ∀ v, Fin (Rank S v) → Fin M.unary
  leafType : ∀ v, Rank S v = 0 → Fin M.nullary
  transitions : ∀ v k (h : Rank S v = k + 1),
    (fun i => edgeType v (Fin.cast h.symm i)) ∈
      M.transition k (h ▸ (S.val.graph.label v).2)
  leaves : ∀ v (h : Rank S v = 0),
    leafType v h ∈ M.leafTransition (h ▸ (S.val.graph.label v).2)

structure FiniteBranch {A : RankedSet} (S : System A 0) (length : ℕ) where
  vertex : Fin (length + 1) → S.val.Vertex
  direction : ∀ i : Fin length, Fin (Rank S (vertex i.castSucc))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i.castSucc) (direction i).val (.inl (vertex i.succ))
  ends : Rank S (vertex (Fin.last length)) = 0

structure InfiniteBranch {A : RankedSet} (S : System A 0) where
  vertex : ℕ → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (i + 1)))

def Run.Accepting {A : RankedSet} {M : UnfoldAutomaton A} {S : System A 0}
    (r : Run M S) : Prop :=
  (∀ k (b : FiniteBranch S k), M.condition.AcceptsFinite
    (List.ofFn (fun i => r.edgeType (b.vertex i.castSucc) (b.direction i)))
    (r.leafType (b.vertex (Fin.last k)) b.ends)) ∧
  (∀ b : InfiniteBranch S, M.condition.AcceptsInfinite
    (fun i => r.edgeType (b.vertex i) (b.direction i)))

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

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords
end Lax369799.FiniteBranchWords

namespace Lax369799.FiniteBranchWords.chain
end Lax369799.FiniteBranchWords.chain

namespace Lax369799.FiniteBranchWords.machine
end Lax369799.FiniteBranchWords.machine
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition
end Lax369799.UnaryComposition
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization
end Lax369799.UnaryFactorization
end

-- Lax369799.AlgebraicOmegaWords
section
namespace Lax369799.AlgebraicOmegaWords
end Lax369799.AlgebraicOmegaWords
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

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers

open RankedSystems Morphisms

structure Cover {A : RankedSet} {n : ℕ} {V W : Type}
    (S : Presentation A n V) (T : Presentation A n W) where
  toFun : V → W
  label : ∀ v, T.label (toFun v) = S.label v
  initial : ∀ v, v ∈ S.initial → toFun v ∈ T.initial
  root : ∀ v, v ∈ S.root → toFun v ∈ T.root
  edge : ∀ v d t, S.edge v d t → T.edge (toFun v) d (Sum.map toFun id t)
  initial_lift : ∀ w, w ∈ T.initial → ∃ v, v ∈ S.initial ∧ toFun v = w
  root_lift : ∀ w, w ∈ T.root → ∃ v, v ∈ S.root ∧ toFun v = w
  edge_lift : ∀ v d t, T.edge (toFun v) d t →
    ∃ s, S.edge v d s ∧ Sum.map toFun id s = t

end Lax369799.PresentationCovers
end

-- Lax369799.FiniteMorphisms
section
namespace Lax369799.FiniteMorphisms

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteAcceptance

structure Morphism {A : RankedSet} {n : ℕ} (S T : FiniteSystem A n) where
  toFun : S.Vertex → T.Vertex
  initial : ∀ v, S.graph.initial v → T.graph.initial (toFun v)
  root : ∀ v, S.graph.root v → T.graph.root (toFun v)
  label : ∀ v, T.graph.label (toFun v) = S.graph.label v
  edge : ∀ v d t, S.graph.edge v d t → T.graph.edge (toFun v) d (Sum.map toFun id t)

end Lax369799.FiniteMorphisms
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
end

-- Lax369799.SyntacticAlgebraTheorems
section
namespace Lax369799.SyntacticAlgebraTheorems
end Lax369799.SyntacticAlgebraTheorems
end

-- Lax369799.FiniteProfiles
section
namespace Lax369799.FiniteProfiles
end Lax369799.FiniteProfiles
end

-- Lax369799.BoundedProfileRefinement
section
namespace Lax369799.BoundedProfileRefinement
end Lax369799.BoundedProfileRefinement
end

-- Lax369799.ResolutionFamilies
section
namespace Lax369799.ResolutionFamilies
end Lax369799.ResolutionFamilies

namespace Lax369799.ResolutionFamilies.Witness
end Lax369799.ResolutionFamilies.Witness
end

-- Lax369799.FiniteResolutionNormalForms
section
namespace Lax369799.FiniteResolutionNormalForms
end Lax369799.FiniteResolutionNormalForms

namespace Lax369799.FiniteResolutionNormalForms.Component
end Lax369799.FiniteResolutionNormalForms.Component
end

-- Lax369799.FlatteningTheorems
section
namespace Lax369799.FlatteningTheorems
end Lax369799.FlatteningTheorems
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
end

-- Lax369799.SystemEvaluation
section
namespace Lax369799.SystemEvaluation
end Lax369799.SystemEvaluation

namespace Lax369799.SystemEvaluation.fillLetter
end Lax369799.SystemEvaluation.fillLetter
end

-- Lax369799.ContextRelabelling
section
namespace Lax369799.ContextRelabelling
end Lax369799.ContextRelabelling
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

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty
end Lax369799.AutomatonProperty
end

-- Lax369799.ExtremalContexts
section
namespace Lax369799.ExtremalContexts
end Lax369799.ExtremalContexts

namespace Lax369799.ExtremalContexts.Boundary
end Lax369799.ExtremalContexts.Boundary
end

-- Lax369799.AlgebraicDecomposition
section
namespace Lax369799.AlgebraicDecomposition
end Lax369799.AlgebraicDecomposition
end

-- Lax369799.VariableCompression
section
namespace Lax369799.VariableCompression
end Lax369799.VariableCompression
end

-- Lax369799.DeterministicPieces
section
namespace Lax369799.DeterministicPieces
end Lax369799.DeterministicPieces
end

-- Lax369799.DeterministicNormalForms
section
namespace Lax369799.DeterministicNormalForms
end Lax369799.DeterministicNormalForms

namespace Lax369799.DeterministicNormalForms.label
end Lax369799.DeterministicNormalForms.label
end

-- Lax369799.ContextSmallification
section
namespace Lax369799.ContextSmallification
end Lax369799.ContextSmallification
end

-- Lax369799.ResolutionCompression
section
namespace Lax369799.ResolutionCompression
end Lax369799.ResolutionCompression
end

-- Lax369799.OptimalResolutions
section
namespace Lax369799.OptimalResolutions
end Lax369799.OptimalResolutions
end

-- Lax369799.ProfileSubstitution
section
namespace Lax369799.ProfileSubstitution
end Lax369799.ProfileSubstitution
end

-- Lax369799.FiniteResolutionApproximation
section
namespace Lax369799.FiniteResolutionApproximation
end Lax369799.FiniteResolutionApproximation
end

-- Lax369799.RootExpansion
section
namespace Lax369799.RootExpansion
end Lax369799.RootExpansion
end

-- Lax369799.PresentationObservations
section
namespace Lax369799.PresentationObservations
end Lax369799.PresentationObservations
end

-- Lax369799.ObservedSubstitution
section
namespace Lax369799.ObservedSubstitution
end Lax369799.ObservedSubstitution
end

-- Lax369799.RootResolutionApproximation
section
namespace Lax369799.RootResolutionApproximation
end Lax369799.RootResolutionApproximation
end

-- Lax369799.InitialResolutionApproximation
section
namespace Lax369799.InitialResolutionApproximation
end Lax369799.InitialResolutionApproximation
end

-- Lax369799.ContextResolutionApproximation
section
namespace Lax369799.ContextResolutionApproximation
end Lax369799.ContextResolutionApproximation
end

-- Lax369799.YieldContinuity
section
namespace Lax369799.YieldContinuity
end Lax369799.YieldContinuity
end

-- Lax369799.FiniteYieldContinuity
section
namespace Lax369799.FiniteYieldContinuity
end Lax369799.FiniteYieldContinuity
end

-- Lax369799.FiniteContinuityOrder
section
namespace Lax369799.FiniteContinuityOrder
end Lax369799.FiniteContinuityOrder
end

-- Lax369799.FiniteYieldMeets
section
namespace Lax369799.FiniteYieldMeets
end Lax369799.FiniteYieldMeets
end

-- Lax369799.ExpandedContinuity
section
namespace Lax369799.ExpandedContinuity
end Lax369799.ExpandedContinuity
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

-- Lax369799.FiniteAutomatonProperty
section
namespace Lax369799.FiniteAutomatonProperty
end Lax369799.FiniteAutomatonProperty
end

-- Lax369799.ExpandedSyntacticAlgebra
section
namespace Lax369799.ExpandedSyntacticAlgebra
end Lax369799.ExpandedSyntacticAlgebra

namespace Lax369799.ExpandedSyntacticAlgebra.SyntacticAlgebra
end Lax369799.ExpandedSyntacticAlgebra.SyntacticAlgebra
end

-- Lax369799.SetSystemAlgebras
section
namespace Lax369799.SetSystemAlgebras.Morphism
end Lax369799.SetSystemAlgebras.Morphism

namespace Lax369799.SetSystemAlgebras

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def UnfoldEquivalent {A : RankedSet} {n : ℕ} (S T : FiniteSystem A n) : Prop :=
  ∃ U : FiniteSystem A n,
    ∃ f : PresentationCovers.Cover U.graph S.graph,
    ∃ g : PresentationCovers.Cover U.graph T.graph,
      Function.Surjective f.toFun ∧ Function.Surjective g.toFun

structure SetAlgebra (A : RankedSet) extends Algebra A where
  unfold_invariant : ∀ n (S T : FiniteSystem A n),
    UnfoldEquivalent S T → eval n S = eval n T
  morphism : ∀ n (S T : FiniteSystem A n), Nonempty (FiniteMorphisms.Morphism S T) →
    sumValue toAlgebra (eval n T) (eval n S) = eval n T

def Below {A : RankedSet} (E : SetAlgebra A) {n : ℕ} (a b : A n) : Prop :=
  sumValue E.toAlgebra a b = a

end Lax369799.SetSystemAlgebras
end

-- Lax369799.BranchMonotonicity
section
namespace Lax369799.BranchMonotonicity

open RankedSystems (RankedSet)

open FinitePresentations SetSystemAlgebras UnaryComposition UnaryFactorization

def ConditionMonotone {A : RankedSet} (E : SetAlgebra A)
    [Fintype (A 1)] [Fintype (A 0)]
    (D : UnfoldAutomata.WordCondition (Fintype.card (A 1)) (Fintype.card (A 0))) : Prop :=
  (∀ w v a b, List.Forall₂ (fun x y => Below E
      ((Fintype.equivFin (A 1)).symm x) ((Fintype.equivFin (A 1)).symm y)) w v →
    Below E ((Fintype.equivFin (A 0)).symm a) ((Fintype.equivFin (A 0)).symm b) →
    D.AcceptsFinite w a → D.AcceptsFinite v b) ∧
  (∀ w v, (∀ i, Below E ((Fintype.equivFin (A 1)).symm (w i))
      ((Fintype.equivFin (A 1)).symm (v i))) →
    D.AcceptsInfinite w → D.AcceptsInfinite v)

end Lax369799.BranchMonotonicity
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

-- Lax369799.BisimAutomata
section
namespace Lax369799.BisimAutomata

open RankedSystems Algebras UnfoldAutomata TransitionEncoding

def Duplicate {H : Type} {n m : ℕ} (b : Fin n → H) : Fin (n * m) → H :=
  fun i => b i.divNat

end Lax369799.BisimAutomata
end

-- Lax369799.FiniteAlgebraMeets
section
namespace Lax369799.FiniteAlgebraMeets

open RankedSystems (RankedSet)

open FinitePresentations SetSystemAlgebras

def family {A : RankedSet} {n k : ℕ} (f : Fin k → A n) : FiniteSystem A n where
  size := k
  graph := {
    label := fun i => ⟨n, f i⟩
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ j : Fin n, d = j.val ∧ t = .inr j
    direction_valid := by rintro v d t ⟨j, rfl, _⟩; exact j.isLt }

def value {A : RankedSet} (E : SetAlgebra A) {n k : ℕ} (f : Fin k → A n) : A n :=
  E.eval n (family f)

end Lax369799.FiniteAlgebraMeets
end

-- Lax369799.FiniteRecurrence
section
namespace Lax369799.FiniteRecurrence

def Recurrent {X : Type} (F : ℕ → Set X) : Set X :=
  {x | ∀ N, ∃ k, N ≤ k ∧ x ∈ F k}

end Lax369799.FiniteRecurrence
end

-- Lax369799.CloneTransitions
section
namespace Lax369799.CloneTransitions

open RankedSystems (RankedSet)

open SetSystemAlgebras BisimAutomata UnfoldAutomata TransitionEncoding

def Closure {H : Type} (B : ∀ n, Set (Fin n → H)) (n : ℕ) : Set (Fin n → H) :=
  {b | ∃ p m, 0 < p ∧ 0 < m ∧ ∃ h : p * m = n,
    ∃ c ∈ B p, b = fun i => Duplicate c (Fin.cast h.symm i)}

def compress {A : RankedSet} (E : SetAlgebra A) {n k : ℕ}
    (b : Fin (n * k) → A 1) : Fin n → A 1 :=
  fun i => FiniteAlgebraMeets.value E (fun j : Fin k => b (finProdFinEquiv (i, j)))

def alpha {A : RankedSet} {V : Type} (E : SetAlgebra A)
    (T : V → ∀ n, Set (Fin (n + 1) → A 1)) (ν : V) (n k : ℕ) : Set (Fin n → A 1) :=
  {c | ∃ (l : ℕ) (h : n * k = l + 1) (b : Fin (l + 1) → A 1),
    b ∈ T ν l ∧ compress E (fun i => b (Fin.cast h i)) = c}

def beta {A : RankedSet} {V : Type} (E : SetAlgebra A)
    (T : V → ∀ n, Set (Fin (n + 1) → A 1)) (ν : V) (n : ℕ) : Set (Fin n → A 1) :=
  FiniteRecurrence.Recurrent (alpha E T ν n)

noncomputable def automaton {P H : Type} [Fintype H] {z : ℕ}
    (B : Set P → ∀ n, Set (Fin n → H)) (leaves : Set P → Set (Fin z))
    (D : WordCondition (Fintype.card H) z) : UnfoldAutomaton (TransitionAlphabet P) where
  unary := Fintype.card H
  nullary := z
  transition := fun n ν => {b | (fun i => (Fintype.equivFin H).symm (b i)) ∈ Closure (B ν) (n + 1)}
  leafTransition := leaves
  condition := D

end Lax369799.CloneTransitions
end

-- Lax369799.CloneRunRefinement
section
namespace Lax369799.CloneRunRefinement

open RankedSystems (RankedSet System)

open TransitionEncoding UnfoldAutomata SetSystemAlgebras

noncomputable def fromTable {P : Type} {Y : RankedSet} [Fintype (Y 1)] [Fintype (Y 0)]
    (T : Set P → ∀ n, Set (Fin (n + 1) → Y 1))
    (leaves : Set P → Set (Fin (Fintype.card (Y 0))))
    (D : WordCondition (Fintype.card (Y 1)) (Fintype.card (Y 0))) :
    UnfoldAutomaton (TransitionAlphabet P) where
  unary := Fintype.card (Y 1)
  nullary := Fintype.card (Y 0)
  transition := fun n ν => {b | (fun i => (Fintype.equivFin (Y 1)).symm (b i)) ∈ T ν n}
  leafTransition := leaves
  condition := D

variable {P : Type} {Y : RankedSet} (E : SetAlgebra Y)
    [Fintype (Y 1)] [Fintype (Y 0)]
    (T : Set P → ∀ n, Set (Fin (n + 1) → Y 1))
    (leaves : Set P → Set (Fin (Fintype.card (Y 0))))
    (D : WordCondition (Fintype.card (Y 1)) (Fintype.card (Y 0)))
    (S : System (TransitionAlphabet P) 0)
    (r : Run (CloneTransitions.automaton (CloneTransitions.beta E T) leaves D) S)

axiom run_refinement
    (hD : Lax369799.BranchMonotonicity.ConditionMonotone E D) (hr : r.Accepting) :
    ∃ U : System (TransitionAlphabet P) 0, Isomorphic (decode U) (decode S) ∧
      ∃ s : Run (fromTable T leaves D) U, s.Accepting

end Lax369799.CloneRunRefinement
end

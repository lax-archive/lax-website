-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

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

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations

namespace Lax369799.FinitePresentations.FiniteSystem
end Lax369799.FinitePresentations.FiniteSystem

namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation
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
end Lax369799.FiniteSyntacticAlgebra

namespace Lax369799.FiniteSyntacticAlgebra.Algebra
end Lax369799.FiniteSyntacticAlgebra.Algebra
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

-- Lax369799.FinitePathEvaluation
section
namespace Lax369799.FinitePathEvaluation
end Lax369799.FinitePathEvaluation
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

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata.FiniteBranch
end Lax369799.UnfoldAutomata.FiniteBranch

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

structure InfiniteBranch {A : RankedSet} (S : System A 0) where
  vertex : ℕ → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (i + 1)))

end Lax369799.UnfoldAutomata
end

-- Lax369799.AlgebraicTransitions
section
namespace Lax369799.AlgebraicTransitions
end Lax369799.AlgebraicTransitions
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers
end Lax369799.PresentationCovers

namespace Lax369799.PresentationCovers.Cover
end Lax369799.PresentationCovers.Cover
end

-- Lax369799.FiniteMorphisms
section
namespace Lax369799.FiniteMorphisms
end Lax369799.FiniteMorphisms

namespace Lax369799.FiniteMorphisms.Morphism
end Lax369799.FiniteMorphisms.Morphism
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

-- Lax369799.FiniteVertexReplacement
section
namespace Lax369799.FiniteVertexReplacement
end Lax369799.FiniteVertexReplacement
end

-- Lax369799.ExpandedCertificates
section
namespace Lax369799.ExpandedCertificates
end Lax369799.ExpandedCertificates

namespace Lax369799.ExpandedCertificates.Certificate
end Lax369799.ExpandedCertificates.Certificate
end

-- Lax369799.SplitExtremal
section
namespace Lax369799.SplitExtremal
end Lax369799.SplitExtremal
end

-- Lax369799.ParallelReplacement
section
namespace Lax369799.ParallelReplacement
end Lax369799.ParallelReplacement
end

-- Lax369799.ChoicePreservingUnary
section
namespace Lax369799.ChoicePreservingUnary
end Lax369799.ChoicePreservingUnary

namespace Lax369799.ChoicePreservingUnary.Expression
end Lax369799.ChoicePreservingUnary.Expression

namespace Lax369799.ChoicePreservingUnary.Expression.choice
end Lax369799.ChoicePreservingUnary.Expression.choice

namespace Lax369799.ChoicePreservingUnary.Expression.eval
end Lax369799.ChoicePreservingUnary.Expression.eval

namespace Lax369799.ChoicePreservingUnary.Expression.leaf
end Lax369799.ChoicePreservingUnary.Expression.leaf

namespace Lax369799.ChoicePreservingUnary.Expression.step
end Lax369799.ChoicePreservingUnary.Expression.step
end

-- Lax369799.ExtremalUnaryTypes
section
namespace Lax369799.ExtremalUnaryTypes
end Lax369799.ExtremalUnaryTypes
end

-- Lax369799.SelectedChoicePreservation
section
namespace Lax369799.SelectedChoicePreservation
end Lax369799.SelectedChoicePreservation
end

-- Lax369799.SelectedParallel
section
namespace Lax369799.SelectedParallel
end Lax369799.SelectedParallel
end

-- Lax369799.ExpandedTransitions
section
namespace Lax369799.ExpandedTransitions
end Lax369799.ExpandedTransitions
end

-- Lax369799.FiniteMarkUnion
section
namespace Lax369799.FiniteMarkUnion
end Lax369799.FiniteMarkUnion
end

-- Lax369799.ContextChoices
section
namespace Lax369799.ContextChoices
end Lax369799.ContextChoices

namespace Lax369799.ContextChoices.restrict
end Lax369799.ContextChoices.restrict
end

-- Lax369799.GraphChoices
section
namespace Lax369799.GraphChoices
end Lax369799.GraphChoices

namespace Lax369799.GraphChoices.restrictRow
end Lax369799.GraphChoices.restrictRow
end

-- Lax369799.RunPresentations
section
namespace Lax369799.RunPresentations
end Lax369799.RunPresentations
end

-- Lax369799.RunBranchObservations
section
namespace Lax369799.RunBranchObservations

open RankedSystems (RankedSet System)

open FinitePresentations FiniteContextualOrder FiniteAcceptance

open FiniteSyntacticAlgebra ExpandedSyntacticAlgebra UnfoldAutomata ExpandedTransitions

/-- A finite graph describing a regular infinite branch of the input. -/
structure RegularBranch {A : RankedSet} (S : System A 0) where
  size : ℕ
  start : Fin size
  next : Fin size → Fin size
  vertex : Fin size → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex start ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (next i)))

end Lax369799.RunBranchObservations
end

-- Lax369799.WordParity
section
namespace Lax369799.WordParity
end Lax369799.WordParity
end

-- Lax369799.PeriodicPaths
section
namespace Lax369799.PeriodicPaths
end Lax369799.PeriodicPaths
end

-- Lax369799.UnfoldBranches
section
namespace Lax369799.UnfoldBranches
end Lax369799.UnfoldBranches
end

-- Lax369799.RegularBranchWords
section
namespace Lax369799.RegularBranchWords

open RankedSystems (RankedSet System)

open UnfoldAutomata RunBranchObservations

def position {A : RankedSet} {S : System A 0} (b : RegularBranch S) : ℕ → Fin b.size
  | 0 => b.start
  | n + 1 => b.next (position b n)

def trace {A : RankedSet} {S : System A 0} (b : RegularBranch S) : InfiniteBranch S where
  vertex := fun n => b.vertex (position b n)
  direction := fun n => b.direction (position b n)
  starts := b.starts
  follows := fun n => b.follows (position b n)

axiom regular_test {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) (r : Run M S) :
    (∀ b : RegularBranch S, M.condition.AcceptsInfinite
      (fun n => r.edgeType ((trace b).vertex n) ((trace b).direction n))) ↔
    (∀ b : InfiniteBranch S, M.condition.AcceptsInfinite
      (fun n => r.edgeType (b.vertex n) (b.direction n)))

end Lax369799.RegularBranchWords
end

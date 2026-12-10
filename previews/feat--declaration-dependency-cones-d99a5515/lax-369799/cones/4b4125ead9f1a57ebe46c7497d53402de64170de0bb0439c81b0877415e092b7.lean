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

end Lax369799.RankedSystems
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

end Lax369799.FinitePresentations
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

abbrev Data (A : RankedSet) (k : ℕ) := Boundary k × (Fin (k + 1) → A 1)

end Lax369799.ExtremalContexts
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

-- Lax369799.SplitExtremal
section
namespace Lax369799.SplitExtremal
end Lax369799.SplitExtremal
end

-- Lax369799.ExtremalUnaryTypes
section
namespace Lax369799.ExtremalUnaryTypes
end Lax369799.ExtremalUnaryTypes
end

-- Lax369799.FiniteVertexReplacement
section
namespace Lax369799.FiniteVertexReplacement
end Lax369799.FiniteVertexReplacement
end

-- Lax369799.FiniteLocalReplacement
section
namespace Lax369799.FiniteLocalReplacement
end Lax369799.FiniteLocalReplacement
end

-- Lax369799.ExtremalSituations
section
namespace Lax369799.ExtremalSituations
end Lax369799.ExtremalSituations
end

-- Lax369799.ExtendedContexts
section
namespace Lax369799.ExtendedContexts

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteSyntacticAlgebra

open FiniteAcceptance ExpandedSyntacticAlgebra

open ExtremalContexts (Data)

inductive Marker where
  | initial
  | root
  deriving DecidableEq

abbrev Piece (A : RankedSet) := A 1 × Set Marker

abbrev Pieces (A : RankedSet) (k : ℕ) := Fin (k + 1) → Piece A

def context {A : RankedSet} {k : ℕ} (p : Pieces A k) : Context A k 0 where
  system := {
    size := k + 2
    graph := {
      label := (ExtremalContexts.normalPresentation
        (A := A) ⟨False, ∅⟩ (fun i => (p i).1)).label
      initial := fun v => v = (0 : Fin (k + 1)).succ ∨
        (v = 0 ∧ Marker.initial ∈ (p 0).2)
      root := fun v => v = 0 ∧ ∃ i, Marker.root ∈ (p i).2
      edge := (ExtremalContexts.normalPresentation
        ⟨False, {i | Marker.initial ∈ (p i.succ).2}⟩ (fun i => (p i).1)).edge
      direction_valid := (ExtremalContexts.normalPresentation
        ⟨False, {i | Marker.initial ∈ (p i.succ).2}⟩ (fun i => (p i).1)).direction_valid } }
  one_hole := (ExtremalContexts.normalContext
    ⟨False, {i | Marker.initial ∈ (p i.succ).2}⟩ (fun i => (p i).1)).one_hole

def normalize {A : RankedSet} {k : ℕ} (p : Pieces A k) : Data A k :=
  ⟨⟨Marker.initial ∈ (p 0).2 ∨ ∃ i, Marker.root ∈ (p i).2,
    {i | Marker.initial ∈ (p i.succ).2}⟩, fun i => (p i).1⟩

def canonical {A : RankedSet} {k : ℕ} (x : Data A k) : Pieces A k :=
  fun i => ⟨x.2 i, {m | match m with
    | .root => x.1.root
    | .initial => Fin.cases x.1.root (fun j => j ∈ x.1.loops) i}⟩

axiom normalize_canonical {A : RankedSet} {k : ℕ} (x : Data A k) :
    normalize (canonical x) = x

end Lax369799.ExtendedContexts
end

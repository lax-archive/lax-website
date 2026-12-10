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

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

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

abbrev FiniteSystem.Vertex {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) := Fin S.size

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

open RankedSystems Morphisms Flattening

noncomputable def holeVertex {A : RankedSet} {k : ℕ} (C : SetContext A k 0) :
    C.system.Vertex := Classical.choose C.one_hole

abbrev BodyVertex {A : RankedSet} {k : ℕ} (C : SetContext A k 0) :=
  {v : C.system.Vertex // v ≠ holeVertex C}

structure Boundary (k : ℕ) where
  initial : Prop
  root : Prop
  loops : Set (Fin k)

noncomputable def piece {A : RankedSet} {k : ℕ} (C : SetContext A k 0)
    (i : Fin (k + 1)) : Presentation (WithHole A k) 1 (BodyVertex C) where
  label := fun v => C.system.graph.label v.val
  initial := fun v => (i = 0 ∧ v.val ∈ C.system.graph.initial) ∨
    ∃ d : Fin k, i = d.succ ∧ C.system.graph.edge (holeVertex C) d.val (.inl v.val)
  root := fun v => v.val ∈ C.system.graph.root
  edge := fun v d t => match t with
    | .inl w => C.system.graph.edge v.val d (.inl w.val)
    | .inr _ => C.system.graph.edge v.val d (.inl (holeVertex C))
  direction_valid := by
    intro v d t ht
    cases t with
    | inl w => exact C.system.graph.direction_valid v.val d _ ht
    | inr i => exact C.system.graph.direction_valid v.val d _ ht

abbrev CopyVertex (k : ℕ) (V : Type) := Option (Fin (k + 1) × V)

/-- `none` is the new hole; `some (i,v)` is vertex v in piece i. -/
def recomposePresentation {A : RankedSet} {k : ℕ} {V : Type}
    (B : Boundary k) (P : Fin (k + 1) → Presentation (WithHole A k) 1 V) :
    Presentation (WithHole A k) 0 (CopyVertex k V) where
  label := fun v => match v with
    | none => ⟨k, Sum.inr ⟨rfl⟩⟩
    | some (i, v) => (P i).label v
  initial := fun v => match v with
    | none => B.initial
    | some (i, v) => i = 0 ∧ v ∈ (P i).initial
  root := fun v => match v with
    | none => B.root
    | some (i, v) => v ∈ (P i).root
  edge := fun v d t => match t with
    | .inr j => Fin.elim0 j
    | .inl w => match v, w with
      | none, none => ∃ i : Fin k, d = i.val ∧ i ∈ B.loops
      | none, some (j, w) => ∃ i : Fin k, d = i.val ∧ j = i.succ ∧ w ∈ (P j).initial
      | some (i, v), none => (P i).edge v d (.inr 0)
      | some (i, v), some (j, w) => i = j ∧ (P i).edge v d (.inl w)
  direction_valid := by
    intro v d t ht
    cases t with
    | inr j => exact Fin.elim0 j
    | inl w =>
      cases v with
      | none =>
        cases w with
        | none => obtain ⟨i, rfl, _⟩ := ht; exact i.isLt
        | some w => obtain ⟨i, rfl, _, _⟩ := ht; exact i.isLt
      | some v =>
        cases w with
        | none => exact (P v.1).direction_valid v.2 d _ ht
        | some w => exact (P v.1).direction_valid v.2 d _ ht.2

end Lax369799.ContextDecomposition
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
namespace Lax369799.FiniteDecomposition.piece
end Lax369799.FiniteDecomposition.piece

namespace Lax369799.FiniteDecomposition

open RankedSystems (RankedSet Presentation)

open Flattening (WithHole IsHole)

open FinitePresentations FiniteContexts

open ContextDecomposition (Boundary CopyVertex recomposePresentation)

noncomputable def holeVertex {A : RankedSet} {k : ℕ} (C : Context A k 0) :
    C.system.Vertex := Classical.choose C.one_hole

end Lax369799.FiniteDecomposition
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

-- Lax369799.FiniteMarkUnion
section
namespace Lax369799.FiniteMarkUnion
end Lax369799.FiniteMarkUnion
end

-- Lax369799.ContextChoices
section
namespace Lax369799.ContextChoices

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteAcceptance

open FiniteDecomposition FiniteSyntacticAlgebra ExpandedSyntacticAlgebra

noncomputable def restrict {A : RankedSet} {k : ℕ} (C : Context A k 0)
    (p : Set C.system.Vertex) : Context A k 0 where
  system := {
    size := C.system.size
    graph := { C.system.graph with
      edge := fun v d t => C.system.graph.edge v d t ∧
        (v = holeVertex C → match t with | .inl w => p w | .inr _ => False)
      direction_valid := fun v d t h => C.system.graph.direction_valid v d t h.1 } }
  one_hole := C.one_hole

end Lax369799.ContextChoices
end

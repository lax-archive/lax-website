-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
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

abbrev RankedMap (A B : RankedSet) := ∀ n, A n → B n

def RankwiseFinite (A : RankedSet) : Prop := ∀ n, Finite (A n)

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

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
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

def ofSetSystem {A : RankedSet} {n : ℕ} (S : SetSystem A n) : FiniteSystem A n :=
  ⟨S.size, S.graph⟩

abbrev Inner {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) (v : V) := (P.label v).2

end Lax369799.FinitePresentations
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

-- Lax369799.SupportedSystems
section
namespace Lax369799.SupportedSystems

open RankedSystems (RankedSet RankedMap)

open FinitePresentations

def FullySupported {A : RankedSet} {n : ℕ} (S : RankedSystems.System A n) : Prop :=
  ∀ i : Fin n, ∃ v d, S.val.graph.edge v d (.inr i)

abbrev System (A : RankedSet) (n : ℕ) := {S : RankedSystems.System A n // FullySupported S}

end Lax369799.SupportedSystems
end

-- Lax369799.SupportedAlgebras
section
namespace Lax369799.SupportedAlgebras
end Lax369799.SupportedAlgebras

namespace Lax369799.SupportedAlgebras.Algebra
end Lax369799.SupportedAlgebras.Algebra
end

-- Lax369799.SupportEvaluation
section
namespace Lax369799.SupportEvaluation
end Lax369799.SupportEvaluation

namespace Lax369799.SupportEvaluation.Observation
end Lax369799.SupportEvaluation.Observation
end

-- Lax369799.SupportedCompletion
section
namespace Lax369799.SupportedCompletion
end Lax369799.SupportedCompletion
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

-- Lax369799.FiniteStructureTheorems
section
namespace Lax369799.FiniteStructureTheorems

open RankedSystems FinitePresentations FiniteMorphisms

def LocallySurjective {A : RankedSet} {n : ℕ} {S T : FiniteSystem A n}
    (f : Morphism S T) : Prop :=
  (∀ w, T.graph.initial w → ∃ v, S.graph.initial v ∧ f.toFun v = w) ∧
  (∀ w, T.graph.root w → ∃ v, S.graph.root v ∧ f.toFun v = w) ∧
  ∀ v d t, T.graph.edge (f.toFun v) d t →
    ∃ s, S.graph.edge v d s ∧ Sum.map f.toFun id s = t

def Folding {A : RankedSet} {n : ℕ} {S T : FiniteSystem A n}
    (f : Morphism S T) : Prop := LocallySurjective f ∧ Function.Surjective f.toFun

end Lax369799.FiniteStructureTheorems
end

-- Lax369799.FiniteRenaming
section
namespace Lax369799.FiniteRenaming

open RankedSystems FinitePresentations FiniteMorphisms FiniteStructureTheorems

def push {A : RankedSet} {m n : ℕ} (σ : Fin m → Fin n) (S : FiniteSystem A m) :
    FiniteSystem A n where
  size := S.size
  graph := {
    label := S.graph.label, initial := S.graph.initial, root := S.graph.root
    edge := fun v d t => ∃ s, S.graph.edge v d s ∧ t = Sum.map id σ s
    direction_valid := by rintro v d t ⟨s,hs,_⟩; exact S.graph.direction_valid v d s hs }

end Lax369799.FiniteRenaming
end

-- Lax369799.ResolutionLifting
section
namespace Lax369799.ResolutionLifting
end Lax369799.ResolutionLifting
end

-- Lax369799.SupportedMorphisms
section
namespace Lax369799.SupportedMorphisms

open RankedSystems (RankedSet)

open FinitePresentations FiniteMorphisms FiniteStructureTheorems

def presentation {A : RankedSet} {n : ℕ} (S : SupportedSystems.System A n) : FiniteSystem A n :=
  ofSetSystem S.val.val

end Lax369799.SupportedMorphisms
end

-- Lax369799.SupportedYields
section
namespace Lax369799.SupportedYields

open RankedSystems (RankedSet)

open FinitePresentations FiniteMorphisms FiniteStructureTheorems

open SupportedMorphisms FiniteRenaming

def InitialYield {A : RankedSet} {m n : ℕ} (S : FiniteSystem A n)
    (T : SupportedSystems.System A m) (σ : Fin m → Fin n) : Prop :=
  ∃ (U : SupportedSystems.System A m) (_a : Morphism (push σ (presentation U)) S)
    (b : Morphism (presentation U) (presentation T)), Folding b

end Lax369799.SupportedYields
end

-- Lax369799.SupportedResolutions
section
namespace Lax369799.SupportedResolutions

open RankedSystems (RankedSet)

open FinitePresentations SupportedMorphisms

structure Resolution {A : RankedSet} {m n : ℕ} (S : FiniteSystem (FiniteSystem A) n)
    (T : SupportedSystems.System (SupportedSystems.System A) m) (τ : Fin m → Fin n) where
  vertex : T.val.val.Vertex → S.Vertex
  variableMap : ∀ v, Fin (T.val.val.graph.label v).1 → Fin (S.graph.label (vertex v)).1
  initial : ∀ v,T.val.val.graph.initial v → S.graph.initial (vertex v)
  resolves : ∀ v, SupportedYields.InitialYield (Inner S.graph (vertex v))
    (T.val.val.graph.label v).2 (variableMap v)
  transition : ∀ v (i : Fin (T.val.val.graph.label v).1) w,
    T.val.val.graph.edge v i.val (.inl w) → S.graph.edge (vertex v) (variableMap v i).val (.inl (vertex w))
  exit : ∀ v (i : Fin (T.val.val.graph.label v).1) j,
    T.val.val.graph.edge v i.val (.inr j) → S.graph.edge (vertex v) (variableMap v i).val (.inr (τ j))

open SupportedYields

open RankedSystems (RankwiseFinite RankedMap)

open Resolutions

end Lax369799.SupportedResolutions
end

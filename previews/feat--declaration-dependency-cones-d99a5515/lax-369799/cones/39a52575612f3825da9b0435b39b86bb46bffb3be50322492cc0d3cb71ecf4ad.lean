-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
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

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms

open RankedSystems

structure Morphism {A : RankedSet} {n : ℕ} (S T : SetSystem A n) where
  toFun : S.Vertex → T.Vertex
  initial : ∀ v, v ∈ S.graph.initial → toFun v ∈ T.graph.initial
  root : ∀ v, v ∈ S.graph.root → toFun v ∈ T.graph.root
  label : ∀ v, T.graph.label (toFun v) = S.graph.label v
  edge : ∀ v d t, S.graph.edge v d t → T.graph.edge (toFun v) d (Sum.map toFun id t)

def Morphism.LocallySurjective {A : RankedSet} {n : ℕ} {S T : SetSystem A n}
    (f : Morphism S T) : Prop :=
  (∀ w ∈ T.graph.initial, ∃ v ∈ S.graph.initial, f.toFun v = w) ∧
  (∀ w ∈ T.graph.root, ∃ v ∈ S.graph.root, f.toFun v = w) ∧
  ∀ v d t, T.graph.edge (f.toFun v) d t →
    ∃ s, S.graph.edge v d s ∧ Sum.map f.toFun id s = t

/-- `UnfoldsTo S T` means that T is an unfolding of S. -/
def UnfoldsTo {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ f : Morphism T S, f.LocallySurjective

end Lax369799.Morphisms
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

-- Lax369799.FiniteStructureTheorems
section
namespace Lax369799.FiniteStructureTheorems
end Lax369799.FiniteStructureTheorems
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution

namespace Lax369799.Resolutions

open RankedSystems Morphisms Flattening Algebras

def rename {A : RankedSet} {m n : ℕ} (σ : Fin m → Fin n)
    (S : SetSystem A m) : SetSystem A n where
  size := S.size
  graph := {
    label := S.graph.label
    initial := S.graph.initial
    root := S.graph.root
    edge := fun v d t => ∃ s, S.graph.edge v d s ∧ t = Sum.map id σ s
    direction_valid := by
      rintro v d t ⟨s, hs, _⟩
      exact S.graph.direction_valid v d s hs }
  reachable := by
    intro v
    obtain ⟨r, hr, hp⟩ := S.reachable v
    refine ⟨r, hr, Relation.ReflTransGen.mono ?_ r v hp⟩
    rintro a b ⟨d, hd⟩
    exact ⟨d, .inl b, hd, rfl⟩

end Lax369799.Resolutions
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming

open RankedSystems Morphisms Resolutions

def renameSystem {A : RankedSet} {m n : ℕ} (σ : Fin m → Fin n) (S : System A m) : System A n :=
  ⟨rename σ S.val, S.property.1, S.property.2.1, by
    intro v d hd
    obtain ⟨t, ht, hu⟩ := S.property.2.2 v d hd
    refine ⟨Sum.map id σ t, ⟨t, ht, rfl⟩, ?_⟩
    rintro u ⟨s, hs, rfl⟩
    exact congrArg (Sum.map id σ) (hu s hs)⟩

end Lax369799.Renaming
end

-- Lax369799.ResolutionLifting
section
namespace Lax369799.ResolutionLifting
end Lax369799.ResolutionLifting
end

-- Lax369799.FlatteningTheorems
section
namespace Lax369799.FlatteningTheorems
end Lax369799.FlatteningTheorems
end

-- Lax369799.SupportedSystems
section
namespace Lax369799.SupportedSystems

open RankedSystems (RankedSet RankedMap)

open FinitePresentations

def FullySupported {A : RankedSet} {n : ℕ} (S : RankedSystems.System A n) : Prop :=
  ∀ i : Fin n, ∃ v d, S.val.graph.edge v d (.inr i)

abbrev System (A : RankedSet) (n : ℕ) := {S : RankedSystems.System A n // FullySupported S}

def rename {A : RankedSet} {m n : ℕ} (σ : Fin m → Fin n)
    (hσ : Function.Surjective σ) (S : System A m) : System A n :=
  ⟨Renaming.renameSystem σ S.val, fun j => by
    obtain ⟨i, rfl⟩ := hσ j
    obtain ⟨v, d, hd⟩ := S.property i
    exact ⟨v, d, .inr i, hd, rfl⟩⟩

end Lax369799.SupportedSystems
end

-- Lax369799.SupportedMorphisms
section
namespace Lax369799.SupportedMorphisms

open RankedSystems (RankedSet)

open FinitePresentations FiniteMorphisms FiniteStructureTheorems

axiom rename_lift {A : RankedSet} {m n : ℕ} (σ : Fin m → Fin n)
    (hσ : Function.Surjective σ) (S : SupportedSystems.System A m)
    (R : SupportedSystems.System A n)
    (f : Morphisms.Morphism R.val.val (Resolutions.rename σ S.val.val)) :
    ∃ U : SupportedSystems.System A m,
      SupportedSystems.rename σ hσ U = R ∧ Morphisms.UnfoldsTo S.val.val U.val.val

end Lax369799.SupportedMorphisms
end

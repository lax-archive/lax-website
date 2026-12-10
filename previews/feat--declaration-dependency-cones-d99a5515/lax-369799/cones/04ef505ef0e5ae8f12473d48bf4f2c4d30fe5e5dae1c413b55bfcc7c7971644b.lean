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

/-- Restrict to reachable vertices and enumerate the resulting finite set. -/
noncomputable def trim {A : RankedSet} {n : ℕ} {V : Type} [Fintype V]
    (S : Presentation A n V) : SetSystem A n := by
  classical
  let W := {v : V // S.Reachable v}
  let e : W ≃ Fin (Fintype.card W) := Fintype.equivFin W
  let g : Fin (Fintype.card W) → V := fun v => (e.symm v).val
  let G : Presentation A n (Fin (Fintype.card W)) := {
    label := fun v => S.label (g v)
    initial := fun v => S.initial (g v)
    root := fun v => S.root (g v)
    edge := fun v d t => S.edge (g v) d (Sum.map g id t)
    direction_valid := fun v d t h => S.direction_valid (g v) d _ h }
  refine ⟨Fintype.card W, G, ?_⟩
  intro v
  obtain ⟨r, hr, hp⟩ := (e.symm v).property
  have rr : S.Reachable r := ⟨r, hr, .refl⟩
  refine ⟨e ⟨r, rr⟩, ?_, ?_⟩
  · change S.initial (g (e ⟨r, rr⟩)) ∨ S.root (g (e ⟨r, rr⟩))
    simp only [g, Equiv.symm_apply_apply]
    exact hr
  · have liftPath : ∀ {a b : V} (h : Relation.ReflTransGen S.Step a b)
        (ha : S.Reachable a) (hb : S.Reachable b),
        Relation.ReflTransGen G.Step (e ⟨a, ha⟩) (e ⟨b, hb⟩) := by
      intro a b h
      induction h with
      | refl => intro ha hb; exact .refl
      | @tail b c h hbc ih =>
        intro ha hc
        have hb : S.Reachable b := by
          obtain ⟨r, hr, hp⟩ := ha
          exact ⟨r, hr, hp.trans h⟩
        apply Relation.ReflTransGen.tail (ih ha hb)
        obtain ⟨d, hd⟩ := hbc
        exact ⟨d, by simpa [G, g] using hd⟩
    simpa using liftPath hp rr (e.symm v).property

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : SetSystem A n) : SetSystem B n where
  size := S.size
  graph := { S.graph with label := fun v => ⟨(S.graph.label v).1,
    f _ (S.graph.label v).2⟩ }
  reachable := S.reachable

noncomputable def uproot {A : RankedSet} {n : ℕ} (S : SetSystem A n) : SetSystem A n :=
  trim { S.graph with initial := S.graph.root, root := ∅ }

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

def IsResolution {A : RankedSet} {m n : ℕ} (S : SetSystem A n)
    (T : System A m) (σ : Fin m → Fin n) : Prop :=
  Nonempty (Morphism (rename σ T.val) S)

abbrev ProfileEntry (B : RankedSet) (n : ℕ) := (m : ℕ) × B m × (Fin m → Fin n)

noncomputable def SmallBound (B : RankedSet) : ℕ := Nat.card (B 0) + Nat.card (B 1) + 1

def SmallMap (B : RankedSet) {m n : ℕ} (σ : Fin m → Fin n) : Prop :=
  ∀ j, Nat.card {i // σ i = j} ≤ SmallBound B

def Profile {A B : RankedSet} (ρ : ∀ n, System A n → B n) {n : ℕ}
    (S : SetSystem A n) : Set (ProfileEntry B n) :=
  {e | ∃ T : System A e.1, IsResolution S T e.2.2 ∧ ρ e.1 T = e.2.1}

def SmallProfile {A B : RankedSet} (ρ : ∀ n, System A n → B n) {n : ℕ}
    (S : SetSystem A n) : Set (ProfileEntry B n) :=
  {e | e ∈ Profile ρ S ∧ SmallMap B e.2.2}

def SmallProfileEquivalent {A B : RankedSet} (ρ : ∀ n, System A n → B n) {n : ℕ}
    (S T : SetSystem A n) : Prop :=
  SmallProfile ρ S = SmallProfile ρ T ∧ SmallProfile ρ (uproot S) = SmallProfile ρ (uproot T)

end Lax369799.Resolutions
end

-- Lax369799.SyntacticAlgebraTheorems
section
namespace Lax369799.SyntacticAlgebraTheorems
end Lax369799.SyntacticAlgebraTheorems
end

-- Lax369799.FiniteProfiles
section
namespace Lax369799.FiniteProfiles

open RankedSystems (RankedSet RankwiseFinite)

open FinitePresentations FiniteContextualOrder FiniteAcceptance

def SmallProfileEquivalent {A B : RankedSet}
    (ρ : ∀ n, RankedSystems.System A n → B n) {n : ℕ} (S T : FiniteSystem A n) : Prop :=
  Resolutions.SmallProfileEquivalent ρ (RankedSystems.trim S.graph) (RankedSystems.trim T.graph)

axiom small_profile_finite {A B : RankedSet} (hB : RankwiseFinite B)
    (ρ : ∀ n, RankedSystems.System A n → B n) (n : ℕ) :
    Finite (Quot (@SmallProfileEquivalent A B ρ n))

end Lax369799.FiniteProfiles
end

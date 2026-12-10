-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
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

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
end

-- Lax369799.SupportPorts
section
namespace Lax369799.SupportPorts

open RankedSystems

def restricted {A B : RankedSet} {n : ℕ} {V : Type}
    (G : Presentation A n V) (m : V → ℕ)
    (σ : ∀ v, Fin (m v) → Fin (G.label v).1)
    (S : ∀ v, System B (m v)) : Presentation (System B) n V where
  label := fun v => ⟨m v, S v⟩
  initial := G.initial
  root := G.root
  edge := fun v d t => ∃ i : Fin (m v), d = i.val ∧ G.edge v (σ v i).val t
  direction_valid := by rintro v d t ⟨i, rfl, _⟩; exact i.isLt

axiom restricted_system {A B : RankedSet} {n : ℕ} {V : Type} [Fintype V]
    (G : Presentation A n V) (m : V → ℕ)
    (σ : ∀ v, Fin (m v) → Fin (G.label v).1) (S : ∀ v, System B (m v))
    (r : V) (hi : G.initial = {r}) (hr : G.root = ∅)
    (ht : ∀ v d, d < (G.label v).1 → ∃! t, G.edge v d t) :
    ∃ T : System (System B) n, T.val = trim (restricted G m σ S)

end Lax369799.SupportPorts
end

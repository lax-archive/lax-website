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

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution

namespace Lax369799.Flattening

open RankedSystems

abbrev Inner {A : RankedSet} {n : ℕ} (S : SetSystem (SetSystem A) n)
    (v : S.Vertex) := (S.graph.label v).2

end Lax369799.Flattening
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

-- Lax369799.Resolutions
section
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

structure FlattenResolution {A : RankedSet} {n : ℕ}
    (S : SetSystem (SetSystem A) n) (T : System (System A) n) where
  vertex : T.val.Vertex → S.Vertex
  variableMap : ∀ v, Fin (T.val.graph.label v).1 → Fin (S.graph.label (vertex v)).1
  initial : ∀ v, v ∈ T.val.graph.initial → vertex v ∈ S.graph.initial
  resolves : ∀ v, IsResolution (Inner S (vertex v)) (T.val.graph.label v).2 (variableMap v)
  transition : ∀ v (i : Fin (T.val.graph.label v).1) w,
    T.val.graph.edge v i.val (.inl w) → S.graph.edge (vertex v) (variableMap v i).val (.inl (vertex w))
  exit : ∀ v (i : Fin (T.val.graph.label v).1) j,
    T.val.graph.edge v i.val (.inr j) → S.graph.edge (vertex v) (variableMap v i).val (.inr j)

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

-- Lax369799.ResolutionCompression
section
namespace Lax369799.ResolutionCompression

open RankedSystems Resolutions Renaming

def compressedPresentation {A : RankedSet} {n : ℕ} (T : System (System A) n)
    (arity : T.val.Vertex → ℕ)
    (τ : ∀ v, Fin (T.val.graph.label v).1 → Fin (arity v))
    (sectionMap : ∀ v, Fin (arity v) → Fin (T.val.graph.label v).1) :
    Presentation (System A) n T.val.Vertex where
  label := fun v => ⟨arity v, renameSystem (τ v) (T.val.graph.label v).2⟩
  initial := T.val.graph.initial
  root := T.val.graph.root
  edge := fun v d t => ∃ i : Fin (arity v), d = i.val ∧ T.val.graph.edge v (sectionMap v i).val t
  direction_valid := by rintro v d t ⟨i, rfl, _⟩; exact i.isLt

axiom compress_flatten_resolution {A : RankedSet} {n : ℕ} (S : SetSystem (SetSystem A) n)
    (T : System (System A) n) (r : FlattenResolution S T)
    (arity : T.val.Vertex → ℕ)
    (τ : ∀ v, Fin (T.val.graph.label v).1 → Fin (arity v))
    (sectionMap : ∀ v, Fin (arity v) → Fin (T.val.graph.label v).1)
    (hσ : ∀ v i, r.variableMap v (sectionMap v (τ v i)) = r.variableMap v i)
    (bound : ℕ) (hb : ∀ v j, Nat.card {i // r.variableMap v (sectionMap v i) = j} ≤ bound) :
    ∃ U : System (System A) n,
      U.val = trim (compressedPresentation T arity τ sectionMap) ∧
      ∃ r' : FlattenResolution S U,
        ∀ v j, Nat.card {i // r'.variableMap v i = j} ≤ bound

end Lax369799.ResolutionCompression
end

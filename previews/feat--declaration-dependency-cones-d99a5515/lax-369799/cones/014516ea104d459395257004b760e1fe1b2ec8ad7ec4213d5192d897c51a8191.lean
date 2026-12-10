-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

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

end Lax369799.FinitePresentations
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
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

-- Lax369799.RootExpansion
section
namespace Lax369799.RootExpansion

open RankedSystems FinitePresentations

def startAtRoots {A : RankedSet} {n : ℕ} {V : Type} (G : Presentation A n V) :
    Presentation A n V := { G with initial := G.root, root := ∅ }

def component {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) (start : Bool) : FiniteSystem A n where
  size := S.size
  graph := { S.graph with initial := if start then S.graph.root else S.graph.initial, root := ∅ }

def pattern {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) : Presentation (FiniteSystem A) n (Bool × V) where
  label := fun v => ⟨(P.label v.2).1, component (Inner P v.2) v.1⟩
  initial := fun v => if v.1 then True else P.root v.2
  root := ∅
  edge := fun v d t => ∃ s, P.edge v.2 d s ∧ t = Sum.map (fun w => (false, w)) id s
  direction_valid := by rintro v d t ⟨s, hs, _⟩; exact P.direction_valid _ _ _ hs

axiom expansion_folding {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) :
    ∃ f : PresentationCovers.Cover (flattenPresentation (pattern P))
      (startAtRoots (flattenPresentation P)), Function.Surjective f.toFun

end Lax369799.RootExpansion
end

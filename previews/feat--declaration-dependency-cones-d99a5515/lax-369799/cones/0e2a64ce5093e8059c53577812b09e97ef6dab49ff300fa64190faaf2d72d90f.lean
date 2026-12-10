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

end Lax369799.RankedSystems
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

-- Lax369799.SupportPorts
section
namespace Lax369799.SupportPorts
end Lax369799.SupportPorts
end

-- Lax369799.ContextPorts
section
namespace Lax369799.ContextPorts

open RankedSystems Flattening

/-- Change the hole's rank and retain every ordinary symbol. -/
def resizeSymbol {A : RankedSet} {m : ℕ} (k : ℕ) : Symbol (WithHole A m) → Symbol (WithHole A k)
  | ⟨r,.inl a⟩ => ⟨r,.inl a⟩
  | ⟨_,.inr _⟩ => ⟨k,.inr ⟨rfl⟩⟩

noncomputable def resizeGraph {A : RankedSet} {m k : ℕ} (C : SetContext A m 0)
    (s : Fin k → Fin m) : Presentation (WithHole A k) 0 C.system.Vertex := by
  classical
  exact {
    label := fun v => resizeSymbol k (C.system.graph.label v)
    initial := C.system.graph.initial
    root := C.system.graph.root
    edge := fun v d t => if IsHole (C.system.graph.label v) then
      ∃ i : Fin k,d = i.val ∧ C.system.graph.edge v (s i).val t
      else C.system.graph.edge v d t
    direction_valid := by
      intro v d t ht
      cases hlabel : C.system.graph.label v with
      | mk r a =>
        cases a with
        | inl a =>
          have hn : ¬IsHole (C.system.graph.label v) := by
            rw [hlabel]; rintro ⟨e,he⟩; cases he
          rw [if_neg hn] at ht
          have hd := C.system.graph.direction_valid v d t ht
          rw [hlabel] at hd
          simpa only [hlabel,resizeSymbol] using hd
        | inr e =>
          have hh : IsHole (C.system.graph.label v) := by rw [hlabel]; exact ⟨e,rfl⟩
          rw [if_pos hh] at ht
          obtain ⟨i,rfl,_⟩ := ht
          simpa only [hlabel,resizeSymbol] using i.isLt }

end Lax369799.ContextPorts
end

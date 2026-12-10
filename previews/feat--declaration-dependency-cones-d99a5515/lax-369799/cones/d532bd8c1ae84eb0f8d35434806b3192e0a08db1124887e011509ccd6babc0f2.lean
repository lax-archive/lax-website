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
namespace Lax369799.FinitePresentations.FiniteSystem
end Lax369799.FinitePresentations.FiniteSystem

namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations

open RankedSystems

def sumPresentation {A : RankedSet} {n : ℕ} {V W : Type}
    (G : Presentation A n V) (H : Presentation A n W) : Presentation A n (V ⊕ W) where
  label := Sum.elim G.label H.label
  initial := Sum.elim G.initial H.initial
  root := Sum.elim G.root H.root
  edge := fun v d t => match v with
    | .inl v => ∃ s, G.edge v d s ∧ t = Sum.map Sum.inl id s
    | .inr w => ∃ s, H.edge w d s ∧ t = Sum.map Sum.inr id s
  direction_valid := by
    intro v d t h
    cases v with
    | inl v => obtain ⟨s, hs, _⟩ := h; exact G.direction_valid v d s hs
    | inr w => obtain ⟨s, hs, _⟩ := h; exact H.direction_valid w d s hs

end Lax369799.FinitePresentations
end

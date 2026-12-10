-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Prod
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

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.UnarySystems
section
namespace Lax369799.UnarySystems

open RankedSystems Morphisms

/-- One copy for each variable, retaining only exits to that variable. -/
def variablePieces {A : RankedSet} {n : ℕ} {V : Type} (G : Presentation A n V) :
    Presentation A n (Fin n × V) where
  label := fun v => G.label v.2
  initial := fun v => G.initial v.2
  root := fun v => G.root v.2
  edge := fun v d t => ∃ s, G.edge v.2 d s ∧
    (∀ i, s = .inr i → i = v.1) ∧ t = Sum.map (fun w => (v.1, w)) id s
  direction_valid := by rintro v d t ⟨s, hs, _, _⟩; exact G.direction_valid _ _ _ hs

end Lax369799.UnarySystems
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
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
namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

end Lax369799.FinitePresentations
end

-- Lax369799.FiniteMorphisms
section
namespace Lax369799.FiniteMorphisms
end Lax369799.FiniteMorphisms
end

-- Lax369799.FiniteStructureTheorems
section
namespace Lax369799.FiniteStructureTheorems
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

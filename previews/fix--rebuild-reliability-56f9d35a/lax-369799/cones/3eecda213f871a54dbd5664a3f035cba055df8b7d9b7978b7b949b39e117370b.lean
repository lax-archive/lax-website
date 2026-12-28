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

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.ClosedUnaryLift
section
namespace Lax369799.ClosedUnaryLift

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def system {A : RankedSet} (initial : Bool) (c : A 0) : FiniteSystem A 1 where
  size := 1
  graph := {
    label := fun _ => ⟨0, c⟩
    initial := fun _ => initial = true
    root := ∅
    edge := fun _ _ _ => False
    direction_valid := fun _ _ _ h => False.elim h }

end Lax369799.ClosedUnaryLift
end

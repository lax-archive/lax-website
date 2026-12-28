-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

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

-- Lax369799.SetSystemAlgebras
section
namespace Lax369799.SetSystemAlgebras
end Lax369799.SetSystemAlgebras
end

-- Lax369799.FiniteAlgebraMeets
section
namespace Lax369799.FiniteAlgebraMeets

open RankedSystems (RankedSet)

open FinitePresentations SetSystemAlgebras

def family {A : RankedSet} {n k : ℕ} (f : Fin k → A n) : FiniteSystem A n where
  size := k
  graph := {
    label := fun i => ⟨n, f i⟩
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ j : Fin n, d = j.val ∧ t = .inr j
    direction_valid := by rintro v d t ⟨j, rfl, _⟩; exact j.isLt }

end Lax369799.FiniteAlgebraMeets
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization

open UnfoldAutomata

structure Buchi (alphabet : ℕ) where
  states : ℕ
  initial : Set (Fin states)
  transition : Fin states → Fin alphabet → Fin states → Prop
  accepting : Set (Fin states)

def Buchi.Accepts {u : ℕ} (B : Buchi u) (w : ℕ → Fin u) : Prop :=
  ∃ r : ℕ → Fin B.states, r 0 ∈ B.initial ∧
    (∀ n, B.transition (r n) (w n) (r (n + 1))) ∧
    {n | r n ∈ B.accepting}.Infinite

end Lax369799.OmegaDeterminization
end

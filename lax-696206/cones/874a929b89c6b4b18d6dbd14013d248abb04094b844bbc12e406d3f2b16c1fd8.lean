-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Data.Finset.Card

-- Lax696206.HomeStates
section
namespace Lax696206.HomeStates

variable {Ω Q : Type}

/-- Every state reaches some state of `H` by reading a word of `F`. -/
def ReachedFromAll (M : DFA Ω Q) (F : Language Ω) (H : Finset Q) : Prop :=
  ∀ q : Q, ∃ h ∈ F, M.evalFrom q h ∈ H

/-- `H` is a set of home states: a set of minimum size such that every state reaches some state
of `H` by reading a word of `F`. -/
def IsHomeStates (M : DFA Ω Q) (F : Language Ω) (H : Finset Q) : Prop :=
  ReachedFromAll M F H ∧ ∀ H' : Finset Q, ReachedFromAll M F H' → H.card ≤ H'.card

end Lax696206.HomeStates
end

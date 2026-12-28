-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Data.Finset.Card

-- Lax696206.StateCompletions
section
namespace Lax696206.StateCompletions

variable {Ω Q : Type}

/-- `f` assigns a completion to every state: a word `f q` of `F` that leads from `q` to a
state of `H`. -/
def IsCompletion (M : DFA Ω Q) (F : Language Ω) (H : Finset Q) (f : Q → List Ω) : Prop :=
  ∀ q : Q, f q ∈ F ∧ M.evalFrom q (f q) ∈ H

end Lax696206.StateCompletions
end

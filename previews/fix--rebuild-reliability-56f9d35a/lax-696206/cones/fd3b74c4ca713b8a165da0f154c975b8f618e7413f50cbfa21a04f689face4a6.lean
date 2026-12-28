-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA

-- Lax696206.CompletedActions
section
namespace Lax696206.CompletedActions

variable {Ω Q : Type}

/-- The completed action of a letter `ω`: `s · η(ω) = (s · ω) · f_{s · ω}`. -/
def η (M : DFA Ω Q) (f : Q → List Ω) (ω : Ω) (s : Q) : Q :=
  M.evalFrom (M.step s ω) (f (M.step s ω))

end Lax696206.CompletedActions
end

-- Lax696206.CompletedWords
section
namespace Lax696206.CompletedWords

open Lax696206.CompletedActions

variable {Ω Q : Type}

/-- The completed word `û_s` of a word `u` from a state `s`: every letter is followed by the
completion of the state that it reaches. -/
def completedWord (M : DFA Ω Q) (f : Q → List Ω) : List Ω → Q → List Ω
  | [], _ => []
  | ω :: u, s => ω :: f (M.step s ω) ++ completedWord M f u (η M f ω s)

end Lax696206.CompletedWords
end

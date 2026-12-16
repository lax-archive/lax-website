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

/-- The completed action of a word: the completed actions of its letters, where a product of
maps applies its left factor first. -/
def ηWord (M : DFA Ω Q) (f : Q → List Ω) (u : List Ω) (s : Q) : Q :=
  u.foldl (fun s' ω => η M f ω s') s

end Lax696206.CompletedActions
end

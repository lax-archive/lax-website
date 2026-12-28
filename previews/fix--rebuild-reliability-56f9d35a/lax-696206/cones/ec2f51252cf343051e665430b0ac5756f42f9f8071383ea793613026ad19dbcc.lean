-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Language

-- Lax696206.Expansions
section
namespace Lax696206.Expansions

/-- The expansions `Exp(u)` of a word `u`: every gap of `u` is filled with a word of `F`. -/
def Exp {Ω : Type} (F : Language Ω) : List Ω → Language Ω
  | [] => F
  | ω :: u => {x | ∃ h ∈ F, ∃ x' ∈ Exp F u, x = h ++ ω :: x'}

end Lax696206.Expansions
end

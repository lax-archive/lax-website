-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod

-- Lax131068.Necklace
section
namespace Lax131068.Necklace

variable {n t q : ℕ}

/-- The number of beads of type `i` of the necklace `c`. -/
def beads (c : Fin n → Fin t) (i : Fin t) : ℕ :=
  (Finset.univ.filter fun b => c b = i).card

end Lax131068.Necklace
end

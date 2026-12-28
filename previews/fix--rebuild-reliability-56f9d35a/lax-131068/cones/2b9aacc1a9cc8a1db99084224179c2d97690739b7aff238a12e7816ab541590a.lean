-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod

-- Lax131068.Necklace
section
namespace Lax131068.Necklace

variable {n t q : ℕ}

/-- The number of cuts of a division: the pairs of consecutive beads given
to different thieves. -/
def cuts (a : Fin n → Fin q) : ℕ :=
  (Finset.univ.filter fun b : Fin n × Fin n =>
    b.1.val + 1 = b.2.val ∧ a b.1 ≠ a b.2).card

end Lax131068.Necklace
end

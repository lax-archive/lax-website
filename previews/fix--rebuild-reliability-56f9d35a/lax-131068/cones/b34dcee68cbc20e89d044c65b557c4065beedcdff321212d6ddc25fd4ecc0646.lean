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

/-- The number of beads of type `i` given to the thief `j`. -/
def share (c : Fin n → Fin t) (a : Fin n → Fin q) (i : Fin t) (j : Fin q) : ℕ :=
  (Finset.univ.filter fun b => c b = i ∧ a b = j).card

/-- Each of the `q` thieves receives one `q`-th of the beads of each type. -/
def IsFair (c : Fin n → Fin t) (a : Fin n → Fin q) : Prop :=
  ∀ i j, q * share c a i j = beads c i

end Lax131068.Necklace
end

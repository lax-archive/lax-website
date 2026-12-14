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

-- Lax131068.NecklaceSplitting
section
namespace Lax131068.NecklaceSplitting

open Lax131068.Necklace

/-- The necklace splitting theorem (Alon 1987, Theorem 1.1). -/
axiom necklace_splitting (n t q : ℕ) (hq : 0 < q) (c : Fin n → Fin t)
    (hc : ∀ i, q ∣ beads c i) :
    ∃ a : Fin n → Fin q, cuts a ≤ t * (q - 1) ∧ IsFair c a

end Lax131068.NecklaceSplitting
end

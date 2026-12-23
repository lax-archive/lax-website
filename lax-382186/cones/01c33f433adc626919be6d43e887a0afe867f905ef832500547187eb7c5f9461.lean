-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Ring.Defs

-- Lax382186.PowerPropagation
section
namespace Lax382186.PowerPropagation

variable {S : Type} [CommSemiring S]

/-- Item 1: `n * s = n * t` implies `n * s^k = n * t^k`. -/
axiom nsmul_pow_eq (s t : S) (n k : ℕ) (h : n • s = n • t) :
    n • s ^ k = n • t ^ k

end Lax382186.PowerPropagation
end

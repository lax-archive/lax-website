-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Ring.Defs

-- Lax382186.PowerPropagation
section
namespace Lax382186.PowerPropagation

variable {S : Type} [CommSemiring S]

/-- Item 2: `s + u = t + u` implies `s^k + (t + u)^k = t^k + (t + u)^k`. -/
axiom pow_add_pow_eq (s t u : S) (k : ℕ) (h : s + u = t + u) :
    s ^ k + (t + u) ^ k = t ^ k + (t + u) ^ k

end Lax382186.PowerPropagation
end

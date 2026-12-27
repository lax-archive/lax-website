-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Order.PrimeIdeal

-- Lax190964.PrimeIdealTheorem
section
namespace Lax190964.PrimeIdealTheorem

/-- If `a ≰ b`, some prime ideal contains `b` but not `a`. -/
axiom exists_prime_ideal {L : Type} [DistribLattice L] [BoundedOrder L] {a b : L}
    (hab : ¬ a ≤ b) : ∃ P : Order.Ideal L, P.IsPrime ∧ a ∉ P ∧ b ∈ P

end Lax190964.PrimeIdealTheorem
end

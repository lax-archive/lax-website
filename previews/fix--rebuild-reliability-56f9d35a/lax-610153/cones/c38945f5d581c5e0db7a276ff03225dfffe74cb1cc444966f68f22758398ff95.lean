-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Nat.Log

-- Lax610153.RandomMate
section
namespace Lax610153.RandomMate

variable {β : Type}

/-- A bound on the number left after the return and mate steps together. -/
def Contracts (pending : ℕ → ℕ) : Prop :=
  ∀ i, 4 * pending (i+1) ≤ 3 * pending i

end Lax610153.RandomMate
end

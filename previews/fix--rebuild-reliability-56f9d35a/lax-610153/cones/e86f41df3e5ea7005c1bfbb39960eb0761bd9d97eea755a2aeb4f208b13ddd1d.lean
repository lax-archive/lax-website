-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Nat.Log

-- Lax610153.RandomMate
section
namespace Lax610153.RandomMate

variable {β : Type}

def rounds (m : ℕ) : ℕ := 3 * Nat.clog 2 m

end Lax610153.RandomMate
end

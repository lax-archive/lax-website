-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Basic

-- Lax610153.CappedWidth
section
namespace Lax610153.CappedWidth

/-- Multiply with both inputs and the result bounded by the cap. -/
def cappedMul (cap a b : ℕ) : ℕ :=
  min cap (min cap a * min cap b)

end Lax610153.CappedWidth
end

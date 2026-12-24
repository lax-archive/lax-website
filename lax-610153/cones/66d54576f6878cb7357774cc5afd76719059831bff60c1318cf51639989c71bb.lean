-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Max
import Mathlib.Data.Int.Interval
import Mathlib.Data.Real.Basic

-- Lax610153.Words
section
namespace Lax610153.Words

variable {α : Type*} (σ : ℤ → α)

/-- A period of the word on the integer interval from -r to r. -/
def HasPeriod (r p : ℤ) : Prop :=
  ∀ t : ℤ, -r ≤ t → t + p ≤ r → σ t = σ (t + p)

end Lax610153.Words
end

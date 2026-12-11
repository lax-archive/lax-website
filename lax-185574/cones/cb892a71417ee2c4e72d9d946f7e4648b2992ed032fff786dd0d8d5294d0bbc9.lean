-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Monotone.Basic

-- Lax185574.BipartiteHomogeneity
section
namespace Lax185574.BipartiteHomogeneity

/-- The order type `otp(ā)` of a tuple of elements of `[t]`: the
comparison of every pair of its entries. -/
def orderType {ℓ t : ℕ} (a : Fin ℓ → Fin t) : Fin ℓ → Fin ℓ → Ordering :=
  fun i j => compare (a i) (a j)

end Lax185574.BipartiteHomogeneity
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fintype.Powerset

-- Lax158776.SwapDecomposition
section
namespace Lax158776.SwapDecomposition

/-- The integer indicator `⟦P⟧` of a proposition: `1` if `P` holds, `0` otherwise. -/
def iv (P : Prop) [Decidable P] : ℤ := if P then 1 else 0

variable {q ℓ : ℕ}

end Lax158776.SwapDecomposition
end

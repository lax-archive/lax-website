-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fintype.Powerset

-- Lax158776.SwapDecomposition
section
namespace Lax158776
end Lax158776

namespace Lax158776.SwapDecomposition
end Lax158776.SwapDecomposition
end

-- Lax158776.SwapFactorization
section
namespace Lax158776.SwapFactorization

open Lax158776.SwapDecomposition

variable {q ℓ : ℕ}

/-- The anti-commutative indicator `u_{gh}(x, y)`: `1` at `(g, h)`, `-1` at `(h, g)`,
and `0` otherwise. -/
def antiComm (g h x y : Fin q) : ℤ :=
  if x = g ∧ y = h then 1 else if x = h ∧ y = g then -1 else 0

end Lax158776.SwapFactorization
end

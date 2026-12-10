-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Order.Monotone.Basic

-- Lax369799.InfiniteRamsey
section
namespace Lax369799
end Lax369799

namespace Lax369799.InfiniteRamsey
end Lax369799.InfiniteRamsey
end

-- Lax369799.WordFactorization
section
namespace Lax369799.WordFactorization

/-- Product of the half-open interval of letters [i,j). -/
def block {M : Type} [Monoid M] (w : ℕ → M) (i j : ℕ) : M :=
  ((List.range' i (j - i)).map w).prod

end Lax369799.WordFactorization
end

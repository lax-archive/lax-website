-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.Option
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
end Lax369799.WordFactorization
end

-- Lax369799.SemigroupFactorization
section
namespace Lax369799.SemigroupFactorization

/-- Product of a nonempty interval [i,j), starting with its first letter. -/
def block {M : Type} [Semigroup M] (w : ℕ → M) (i j : ℕ) : M :=
  ((List.range' (i + 1) (j - i - 1)).map w).foldl (· * ·) (w i)

axiom factorization {M V : Type} [Semigroup M] [Finite M] [Finite V]
    (w : ℕ → M) (v : ℕ → V) :
    ∃ (cut : ℕ → ℕ) (a e : M) (r : V), StrictMono cut ∧ 0 < cut 0 ∧
      e * e = e ∧ a * e = a ∧ (∀ i, v (cut i) = r) ∧
      (∀ i, block w 0 (cut i) = a) ∧
      (∀ i j, i < j → block w (cut i) (cut j) = e)

end Lax369799.SemigroupFactorization
end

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

/-- **Homogeneous rectangles.** Every coloring of pairs of
`ℓ`-tuples from `[t]` with `k` colors is determined by the order types
on `I^ℓ × J^ℓ`, for some sets `I` and `J` of size `U_{k,ℓ}(t)`, where
`U_{k,ℓ}` is unbounded and non-decreasing. -/
axiom exists_orderType_homogeneous (k ℓ : ℕ) :
    ∃ U : ℕ → ℕ, Monotone U ∧ (∀ m : ℕ, ∃ t : ℕ, m ≤ U t) ∧
      ∀ (t : ℕ) (c : (Fin ℓ → Fin t) → (Fin ℓ → Fin t) → Fin k),
        ∃ I J : Finset (Fin t), I.card = U t ∧ J.card = U t ∧
          ∀ a a' b b' : Fin ℓ → Fin t,
            (∀ i, a i ∈ I) → (∀ i, a' i ∈ I) → (∀ i, b i ∈ J) → (∀ i, b' i ∈ J) →
            orderType a = orderType a' → orderType b = orderType b' →
            c a b = c a' b'

end Lax185574.BipartiteHomogeneity
end

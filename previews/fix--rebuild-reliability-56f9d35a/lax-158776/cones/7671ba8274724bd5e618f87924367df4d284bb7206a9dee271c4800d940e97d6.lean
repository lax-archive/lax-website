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

/-- The swap term `K_S(s, w, s', w')`: at the indices in `S` the strings `s', w'`
are compared swapped, at the remaining indices a correction factor is applied. -/
def swapTerm (S : Finset (Fin ℓ)) (s w s' w' : Fin ℓ → Fin q) : ℤ :=
  (∏ i ∈ S, iv (s i = w' i ∧ w i = s' i)) *
    ∏ i ∈ Sᶜ, (iv (s i = s' i ∧ w i = w' i) - iv (s i = w' i ∧ w i = s' i))

/-- `⟦s = s', w = w'⟧ = ∑_{S ⊆ [ℓ]} K_S(s, w, s', w')`. -/
axiom iv_eq_sum_swapTerm (s w s' w' : Fin ℓ → Fin q) :
    iv (s = s' ∧ w = w') = ∑ S : Finset (Fin ℓ), swapTerm S s w s' w'

end Lax158776.SwapDecomposition
end

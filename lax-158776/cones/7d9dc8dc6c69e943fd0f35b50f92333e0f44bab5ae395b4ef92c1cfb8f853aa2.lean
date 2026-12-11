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

/-- Lemma 3: `K_S(s, w, s', w')` is a sum over `g, h ∈ [q]^ℓ` with `g_i < h_i` for all
`i ∉ S` of a product of a factor in `s, w` and a factor in `s', w'`. -/
axiom swapTerm_eq_sum (S : Finset (Fin ℓ)) (s w s' w' : Fin ℓ → Fin q) :
    swapTerm S s w s' w' =
      ∑ g : Fin ℓ → Fin q, ∑ h : Fin ℓ → Fin q,
        if ∀ i ∉ S, g i < h i then
          ((∏ i ∈ S, iv (s i = g i ∧ w i = h i)) *
              ∏ i ∈ Sᶜ, antiComm (g i) (h i) (s i) (w i)) *
            ((∏ i ∈ S, iv (s' i = h i ∧ w' i = g i)) *
              ∏ i ∈ Sᶜ, antiComm (g i) (h i) (s' i) (w' i))
        else 0

end Lax158776.SwapFactorization
end

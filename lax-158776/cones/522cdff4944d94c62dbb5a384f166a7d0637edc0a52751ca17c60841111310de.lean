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

-- Lax158776.SwapSupport
section
namespace Lax158776.SwapSupport

open Lax158776.SwapDecomposition

variable {q ℓ : ℕ}

/-- The support `𝒮_{s,w'}`: the pairs `(w, s')` for which `K_S(s, w, s', w')` is nonzero. -/
def support (S : Finset (Fin ℓ)) (s w' : Fin ℓ → Fin q) :
    Finset ((Fin ℓ → Fin q) × (Fin ℓ → Fin q)) :=
  {p | swapTerm S s p.1 p.2 w' ≠ 0}

/-- Lemma 4, first bound: at most `q ^ (2ℓ - |S|)` pairs `(s, w')` have a nonempty support. -/
axiom card_support_nonempty_le (S : Finset (Fin ℓ)) :
    (Finset.univ.filter fun p : (Fin ℓ → Fin q) × (Fin ℓ → Fin q) =>
        (support S p.1 p.2).Nonempty).card ≤ q ^ (2 * ℓ - S.card)

end Lax158776.SwapSupport
end

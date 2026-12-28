-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset

-- Lax428416.RootCount
section
namespace Lax428416.RootCount

open scoped BigOperators

axiom integrate {S : Type*} {R : S → Type*} (strata : Finset S)
    (roots : (s : S) → Finset (R s)) (m : (s : S) → R s → ℕ)
    (weight : S → ℤ) (μ : ℕ)
    (hdeg : ∀ s ∈ strata, ∑ a ∈ roots s, m s a = μ) :
    (∑ j ∈ Finset.range μ, ∑ s ∈ strata,
      weight s * ((∑ a ∈ roots s, if j < m s a then 1 else 0 : ℕ) : ℤ)) =
        (∑ s ∈ strata, weight s) * μ

end Lax428416.RootCount
end

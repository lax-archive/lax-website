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

axiom layers {ι : Type*} (roots : Finset ι) (m : ι → ℕ) (μ : ℕ)
    (hm : ∀ a ∈ roots, m a ≤ μ) :
    (∑ j ∈ Finset.range μ, ∑ a ∈ roots, if j < m a then 1 else 0) =
      ∑ a ∈ roots, m a

end Lax428416.RootCount
end

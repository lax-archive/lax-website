-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.BigOperators

-- Lax552819.GridCounting
section
namespace Lax552819.GridCounting

axiom cell_bound {I : Type} [Fintype I] (s D : ℕ) (z r c : I → ℕ)
    (both : s^2 ≤ 2 * ∑ i, z i)
    (capacity : ∀ i, z i ≤ D+1) (rectangle : ∀ i, z i ≤ r i*c i)
    (rows : ∑ i, r i ≤ 8*s*(D+1)^2) (columns : ∑ i, c i ≤ 8*s*(D+1)^2) :
    s^2 ≤ 256*(D+1)^5

end Lax552819.GridCounting
end

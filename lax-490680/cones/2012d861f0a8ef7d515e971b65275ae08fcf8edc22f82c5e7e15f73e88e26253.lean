-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card

-- Lax490680.Intersections
section
namespace Lax490680.Intersections

variable {l r K m : ℕ}

axiom sets (hk : 0 < K) (hr : 0 < r) (hl : l = r*K) (many : m ≤ 2^r) :
    ∃ T : Fin m → Finset (Fin l × Fin (16*K)), (∀ i, (T i).card = l) ∧
      ∀ i j, i ≠ j → (T i ∩ T j).card * K < l

end Lax490680.Intersections
end

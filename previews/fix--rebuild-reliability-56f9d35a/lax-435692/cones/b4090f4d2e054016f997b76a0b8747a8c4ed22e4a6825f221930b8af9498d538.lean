-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.Basic
import Mathlib.Tactic.Ring

-- Lax435692.Blocks
section
namespace Lax435692.Blocks

axiom iterate_bound (r F : ℕ → ℕ) (n : ℕ) (hr : Antitone r) (hn : r 0 ≤ n)
    (hF : Monotone F) (hid : ∀ u, 0 < u → u ≤ F u)
    (hblock : ∀ t l, 0 < r t → (∀ j < l, r (t + j) = r t) →
      t + l + 1 ≤ F (t + 1)) :
    ∃ t, t + 1 ≤ F^[n] 1 ∧ r t = 0

end Lax435692.Blocks
end

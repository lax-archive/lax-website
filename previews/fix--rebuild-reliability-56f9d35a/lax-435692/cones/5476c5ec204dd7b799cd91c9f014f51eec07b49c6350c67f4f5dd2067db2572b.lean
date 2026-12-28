-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.Basic
import Mathlib.Tactic.Ring

-- Lax435692.Blocks
section
namespace Lax435692.Blocks

axiom tower_step {a u : ℕ} (ha : 1 ≤ a) (hu : 1 ≤ u) :
    u + a ^ u ≤ (1 + a) ^ u

end Lax435692.Blocks
end

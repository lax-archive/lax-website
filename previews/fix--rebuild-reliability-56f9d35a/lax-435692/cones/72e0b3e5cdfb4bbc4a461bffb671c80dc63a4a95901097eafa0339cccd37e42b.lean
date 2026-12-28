-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.Basic
import Mathlib.Tactic.Ring

-- Lax435692.Blocks
section
namespace Lax435692.Blocks

def tower (a n : ℕ) := (fun u => a ^ u)^[n] 1

end Lax435692.Blocks
end

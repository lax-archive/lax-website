-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Data.Nat.Find

-- Lax490680.Scale
section
namespace Lax490680.Scale

def quota (B D v y : ℕ) := min (v^(2*(D+16))) (y/(10*B))

end Lax490680.Scale
end

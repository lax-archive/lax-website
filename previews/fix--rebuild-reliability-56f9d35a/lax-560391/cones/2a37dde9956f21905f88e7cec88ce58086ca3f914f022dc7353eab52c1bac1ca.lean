-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax560391.ChordalGraphs
section
namespace Lax560391.ChordalGraphs

/-- The next vertex index, wrapping from the last index to zero. -/
def cyclicSucc (n : ℕ) (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

end Lax560391.ChordalGraphs
end

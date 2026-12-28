-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

variable {r : ℕ}

/-- The length-prefixed array at address `v`: `[mem (v + 1), …, mem (v + mem v)]`. -/
def outputList (mem : ℕ → ℕ) (v : ℕ) : List ℕ :=
  (List.range (mem v)).map fun i => mem (v + 1 + i)

end Lax321932.WordRAM
end

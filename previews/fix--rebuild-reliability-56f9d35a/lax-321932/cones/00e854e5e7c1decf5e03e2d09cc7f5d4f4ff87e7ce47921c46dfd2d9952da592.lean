-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

/-- The data of a machine: register contents and memory. -/
structure Data (r : ℕ) where
  /-- The contents of the registers. -/
  regs : Fin r → ℕ
  /-- The contents of memory, by address. -/
  mem : ℕ → ℕ

variable {r : ℕ}

/-- Set register `i` to `v`. -/
def Data.set (x : Data r) (i : Fin r) (v : ℕ) : Data r := ⟨Function.update x.regs i v, x.mem⟩

end Lax321932.WordRAM
end

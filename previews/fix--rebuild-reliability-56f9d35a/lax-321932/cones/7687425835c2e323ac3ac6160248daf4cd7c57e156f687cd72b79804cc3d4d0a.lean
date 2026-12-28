-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

/-- The conditions on which a program branches. -/
inductive Cond (r : ℕ) where
  /-- Registers `i` and `j` hold equal numbers. -/
  | eq (i j : Fin r)
  /-- Register `i` holds a smaller number than register `j`. -/
  | lt (i j : Fin r)

/-- The data of a machine: register contents and memory. -/
structure Data (r : ℕ) where
  /-- The contents of the registers. -/
  regs : Fin r → ℕ
  /-- The contents of memory, by address. -/
  mem : ℕ → ℕ

variable {r : ℕ}

/-- Whether a condition holds of the register contents. -/
def Cond.Holds : Cond r → Data r → Prop
  | .eq i j, x => x.regs i = x.regs j
  | .lt i j, x => x.regs i < x.regs j

end Lax321932.WordRAM
end

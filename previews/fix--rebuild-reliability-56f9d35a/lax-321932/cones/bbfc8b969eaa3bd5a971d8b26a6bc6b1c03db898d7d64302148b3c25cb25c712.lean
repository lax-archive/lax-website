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

/-- A machine state: the index of the next instruction, and the data. -/
structure State (r : ℕ) where
  /-- The program counter: the index of the next instruction. -/
  pc : ℕ
  /-- Register contents and memory. -/
  data : Data r

variable {r : ℕ}

/-- The initial data on an input: all registers `0`, the input length at address `0` and
the input entries at addresses `1, …, n`, all other memory `0`. -/
def Data.init (input : List ℕ) : Data r where
  regs _ := 0
  mem a := if a = 0 then input.length else input.getD (a - 1) 0

/-- The initial state on an input: the program counter at `0`, and `Data.init input`. -/
def State.init (input : List ℕ) : State r := ⟨0, .init input⟩

end Lax321932.WordRAM
end

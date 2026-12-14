-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

/-- The binary operations of the word RAM. -/
inductive BinOp where
  /-- Addition. -/
  | add
  /-- Truncated subtraction. -/
  | sub
  /-- Multiplication. -/
  | mul
  /-- Division, rounding down, with `x / 0 = 0`. -/
  | div
  /-- Remainder, with `x % 0 = x`. -/
  | mod
  /-- Bitwise and. -/
  | and
  /-- Bitwise or. -/
  | or
  /-- Bitwise exclusive or. -/
  | xor
  /-- Shift left: `x <<< y = x * 2 ^ y`. -/
  | shiftLeft
  /-- Shift right: `x >>> y = x / 2 ^ y`. -/
  | shiftRight

variable {r : ℕ}

end Lax321932.WordRAM
end

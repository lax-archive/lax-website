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

/-- The operations of the standard basis: the binary operations, and reading the word
width. -/
inductive StandardOp where
  /-- A binary operation. -/
  | bin (f : BinOp)
  /-- The word width, an operation without arguments. -/
  | width

/-- The number of arguments of a standard operation. -/
def StandardOp.arity : StandardOp → ℕ
  | .bin _ => 2
  | .width => 0

/-- The conditions on which a program branches. -/
inductive Cond (r : ℕ) where
  /-- Registers `i` and `j` hold equal numbers. -/
  | eq (i j : Fin r)
  /-- Register `i` holds a smaller number than register `j`. -/
  | lt (i j : Fin r)

/-- The data instructions. Registers are named in the instruction; memory is addressed
through the contents of a register. -/
inductive Op (r : ℕ) where
  /-- `const d v` sets register `d` to the constant `v`. -/
  | const (d : Fin r) (v : ℕ)
  /-- `copy d s` sets register `d` to the contents of register `s`. -/
  | copy (d s : Fin r)
  /-- `alu f d args` sets register `d` to the operation `f` applied to the registers
  `args`. -/
  | alu (f : StandardOp) (d : Fin r) (args : Fin f.arity → Fin r)
  /-- `load d a` sets register `d` to the memory cell whose address is in register `a`. -/
  | load (d a : Fin r)
  /-- `store a s` sets the memory cell whose address is in register `a` to register `s`. -/
  | store (a s : Fin r)

/-- Instructions: data instructions, jumps, conditional branches, halting, and random
sampling. Jump and branch targets are instruction indices. -/
inductive Instr (r : ℕ) where
  /-- Execute a data instruction and proceed to the next instruction. -/
  | op (o : Op r)
  /-- Proceed to instruction `t`. -/
  | jump (t : ℕ)
  /-- Proceed to instruction `t` if `c` holds, and to the next instruction otherwise. -/
  | branch (c : Cond r) (t : ℕ)
  /-- Halt with the contents of register `i` as result. -/
  | halt (i : Fin r)
  /-- Random sampling into register `dst`; a deterministic run faults on it. -/
  | rand (dst src : Fin r)

/-- A program over `r` registers is a list of instructions, indexed by the program
counter. -/
abbrev Program (r : ℕ) := List (Instr r)

variable {r : ℕ}

end Lax321932.WordRAM
end

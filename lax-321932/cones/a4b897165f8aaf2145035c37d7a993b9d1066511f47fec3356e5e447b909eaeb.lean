-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

/-- A natural number fits a `w`-bit word if it is below `2 ^ w`. -/
def Fits (w v : ℕ) : Prop := v < 2 ^ w

/-- Whether a number fits a word is decidable. -/
instance (w v : ℕ) : Decidable (Fits w v) := inferInstanceAs (Decidable (v < 2 ^ w))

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

/-- The value of a binary operation on natural numbers. Whether the value fits a word is
checked by the instruction that writes it. -/
def BinOp.eval : BinOp → ℕ → ℕ → ℕ
  | .add, x, y => x + y
  | .sub, x, y => x - y
  | .mul, x, y => x * y
  | .div, x, y => x / y
  | .mod, x, y => x % y
  | .and, x, y => x &&& y
  | .or, x, y => x ||| y
  | .xor, x, y => x ^^^ y
  | .shiftLeft, x, y => x <<< y
  | .shiftRight, x, y => x >>> y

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

/-- The value of a standard operation at word width `w`; it is always defined. -/
def StandardOp.eval (w : ℕ) : (f : StandardOp) → (Fin f.arity → ℕ) → Option ℕ
  | .bin f, x => some (f.eval (x (0 : Fin 2)) (x (1 : Fin 2)))
  | .width, _ => some w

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

/-- The data of a machine: register contents and memory. -/
structure Data (r : ℕ) where
  /-- The contents of the registers. -/
  regs : Fin r → ℕ
  /-- The contents of memory, by address. -/
  mem : ℕ → ℕ

variable {r : ℕ}

/-- Set register `i` to `v`. -/
def Data.set (x : Data r) (i : Fin r) (v : ℕ) : Data r := ⟨Function.update x.regs i v, x.mem⟩

/-- Set the memory cell at address `a` to `v`. -/
def Data.write (x : Data r) (a v : ℕ) : Data r := ⟨x.regs, Function.update x.mem a v⟩

/-- Set register `i` to `v` if `v` fits a `w`-bit word, and fault otherwise. -/
def Data.put (w : ℕ) (x : Data r) (i : Fin r) (v : ℕ) : Option (Data r) :=
  if Fits w v then some (x.set i v) else none

/-- The effect of a data instruction at word width `w`, or `none` if it faults. Only
constants and operations can produce a number that does not fit a word, and they fault when
they do. -/
def Op.eval (w : ℕ) : Op r → Data r → Option (Data r)
  | .const d v, x => x.put w d v
  | .copy d s, x => some (x.set d (x.regs s))
  | .alu f d args, x => do
      let value ← StandardOp.eval w f (x.regs ∘ args)
      x.put w d value
  | .load d a, x => some (x.set d (x.mem (x.regs a)))
  | .store a s, x => some (x.write (x.regs a) (x.regs s))

end Lax321932.WordRAM
end

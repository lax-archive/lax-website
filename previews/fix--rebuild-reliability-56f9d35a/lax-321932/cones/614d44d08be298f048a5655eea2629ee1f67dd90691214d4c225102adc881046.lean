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

/-- Set register `i` to `v`. -/
def Data.set (x : Data r) (i : Fin r) (v : ℕ) : Data r := ⟨Function.update x.regs i v, x.mem⟩

/-- Set the memory cell at address `a` to `v`. -/
def Data.write (x : Data r) (a v : ℕ) : Data r := ⟨x.regs, Function.update x.mem a v⟩

/-- Set register `i` to `v` if `v` fits a `w`-bit word, and fault otherwise. -/
def Data.put (w : ℕ) (x : Data r) (i : Fin r) (v : ℕ) : Option (Data r) :=
  if Fits w v then some (x.set i v) else none

/-- Whether a condition holds of the register contents. -/
def Cond.Holds : Cond r → Data r → Prop
  | .eq i j, x => x.regs i = x.regs j
  | .lt i j, x => x.regs i < x.regs j

/-- Whether a condition holds is decidable. -/
instance (c : Cond r) (x : Data r) : Decidable (c.Holds x) :=
  match c with
  | .eq i j => inferInstanceAs (Decidable (x.regs i = x.regs j))
  | .lt i j => inferInstanceAs (Decidable (x.regs i < x.regs j))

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

/-- The outcome of a step: the next state, halting with a result, or a fault. -/
inductive Outcome (r : ℕ) where
  /-- The run continues in the given state. -/
  | next (s : State r)
  /-- The run halts with the given result. -/
  | halt (v : ℕ)
  /-- The run faults. -/
  | fault

/-- One step of program `p` at word width `w`: execute the instruction at the program
counter. Running off the end of the program faults. -/
def step (w : ℕ) (p : Program r) (s : State r) : Outcome r :=
  match p[s.pc]? with
  | none => .fault
  | some (.op o) =>
    match o.eval w s.data with
    | some x => .next ⟨s.pc + 1, x⟩
    | none => .fault
  | some (.jump t) => .next ⟨t, s.data⟩
  | some (.branch c t) => .next ⟨if c.Holds s.data then t else s.pc + 1, s.data⟩
  | some (.halt i) => .halt (s.data.regs i)
  | some (.rand _ _) => .fault

/-- One step of `p` at word width `w` leads from `s` to `t`. -/
def Next (w : ℕ) (p : Program r) (s t : State r) : Prop := step w p s = .next t

/-- `Runs w p s t n`: running `p` at word width `w` leads from `s` to `t` in exactly `n`
steps, none of which halts or faults. -/
inductive Runs (w : ℕ) (p : Program r) : State r → State r → ℕ → Prop
  /-- Every state is reached from itself in zero steps. -/
  | refl (s : State r) : Runs w p s s 0
  /-- A run followed by one more step. -/
  | tail (s t u : State r) (n : ℕ) : Runs w p s t n → Next w p t u → Runs w p s u (n + 1)

/-- The length-prefixed array at address `v`: `[mem (v + 1), …, mem (v + mem v)]`. -/
def outputList (mem : ℕ → ℕ) (v : ℕ) : List ℕ :=
  (List.range (mem v)).map fun i => mem (v + 1 + i)

/-- `ExecutesList w p s l n`: running `p` at word width `w` from `s` halts after exactly `n`
instructions, the final `halt` included, with a result address at which the memory just
before halting holds `l` as a length-prefixed array. The last address of the array must fit
a word, including the header address when `l` is empty. -/
def ExecutesList (w : ℕ) (p : Program r) (s : State r) (l : List ℕ) (n : ℕ) : Prop :=
  ∃ t m v, Runs w p s t m ∧ step w p t = .halt v ∧ outputList t.data.mem v = l ∧
    Fits w (v + l.length) ∧ n = m + 1

end Lax321932.WordRAM
end

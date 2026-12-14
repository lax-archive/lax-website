-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.List.Basic
import Mathlib.Data.Set.Basic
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

/-- The initial data on an input: all registers `0`, the input length at address `0` and
the input entries at addresses `1, …, n`, all other memory `0`. -/
def Data.init (input : List ℕ) : Data r where
  regs _ := 0
  mem a := if a = 0 then input.length else input.getD (a - 1) 0

/-- The initial state on an input: the program counter at `0`, and `Data.init input`. -/
def State.init (input : List ℕ) : State r := ⟨0, .init input⟩

/-- An input fits word width `w` if its length and all its entries do. -/
def InputFits (w : ℕ) (input : List ℕ) : Prop :=
  Fits w input.length ∧ ∀ v ∈ input, Fits w v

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

-- Lax808846.Ram
section
namespace Lax808846.Ram

/-- An instruction. Every number naming a cell is read, except that
the first one names the destination for instructions that write a cell,
and the cell holding the destination address for `store`. `set` carries
a literal value; `jump`, `jzero`, and `jeof` carry program labels,
which are not data-memory addresses. -/
inductive Instr
  /-- Set cell `a` to the literal `n`. -/
  | set (a n : ℕ)
  /-- Set cell `a` to the contents of the cell whose address cell `b`
  holds. -/
  | load (a b : ℕ)
  /-- Set the cell whose address cell `a` holds to the contents of cell
  `b`. -/
  | store (a b : ℕ)
  /-- Set cell `a` to the sum of cells `b` and `c`, wrapping around
  modulo `2 ^ w`. -/
  | add (a b c : ℕ)
  /-- Set cell `a` to the difference of cells `b` and `c`, truncated at
  zero rather than wrapping around. -/
  | sub (a b c : ℕ)
  /-- Set cell `a` to the product of cells `b` and `c`, wrapping around
  modulo `2 ^ w`. -/
  | mul (a b c : ℕ)
  /-- Set cell `a` to the quotient of cells `b` and `c`, rounding
  towards zero; division by zero yields zero. -/
  | div (a b c : ℕ)
  /-- Set cell `a` to the bitwise conjunction of cells `b` and `c`. -/
  | and (a b c : ℕ)
  /-- Set cell `a` to cell `b` shifted left by the number of bits cell
  `c` holds, wrapping around modulo `2 ^ w`; a shift by `w` or more
  yields zero. -/
  | shiftl (a b c : ℕ)
  /-- Set cell `a` to the bitwise complement `2 ^ w - 1 - m[b]` of cell
  `b` within the word length. -/
  | not (a b : ℕ)
  /-- Continue at instruction `l`. -/
  | jump (l : ℕ)
  /-- Continue at instruction `l` if cell `a` is zero. -/
  | jzero (a l : ℕ)
  /-- Continue at instruction `l` exactly when the remaining input tape
  is empty. This test does not consume input. -/
  | jeof (l : ℕ)
  /-- Write the original input length, reduced to a word, into cell `a`. -/
  | inputLength (a : ℕ)
  /-- Read original input at the word index in cell `b` into cell `a`,
  returning zero outside the input. Read the index before writing `a`,
  even when the two cell addresses coincide. Do not consume input. -/
  | inputLoad (a b : ℕ)
  /-- Halt. -/
  | halt
  /-- Read the next number of the input tape into cell `a`, or halt if
  the tape is exhausted. -/
  | read (a : ℕ)
  /-- Append the contents of cell `a` to the output tape. -/
  | write (a : ℕ)

/-- A program: a finite sequence of instructions, numbered from `0`. -/
abbrev Program : Type := List Instr

/-- A machine state: the program counter, the contents of every memory
cell, the immutable original input array, the remaining sequential input
tape, and the output tape written so far. -/
structure State where
  /-- The number of the instruction to be executed next. -/
  pc : ℕ
  /-- The contents of the memory cells; only the cells with number below
  `2 ^ w` are ever addressed. -/
  mem : ℕ → ℕ
  /-- The original read-only input, unchanged by every instruction. -/
  input : List ℕ
  /-- The numbers still to be read from the input tape. -/
  inp : List ℕ
  /-- The numbers written to the output tape so far. -/
  out : List ℕ

/-- The memory `m` with cell `a` set to `v`, at word length `w`: the
address and the value written are both taken modulo `2 ^ w`. -/
def setCell (w : ℕ) (m : ℕ → ℕ) (a v : ℕ) : ℕ → ℕ :=
  fun b => if b = a % 2 ^ w then v % 2 ^ w else m b

/-- The effect of one instruction on the state at word length `w`, or
`none` if it halts the machine, which a `halt` instruction and a read
from an exhausted input tape do. Data values, input indices, and
data-memory addresses are reduced modulo `2 ^ w`; program labels and
the counter are not. -/
def Instr.effect (w : ℕ) : Instr → State → Option State
  | set a n, s => some { s with pc := s.pc + 1, mem := setCell w s.mem a n }
  | load a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (s.mem (b % 2 ^ w) % 2 ^ w)) }
  | store a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem (s.mem (a % 2 ^ w)) (s.mem (b % 2 ^ w)) }
  | add a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) + s.mem (c % 2 ^ w)) }
  | sub a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) - s.mem (c % 2 ^ w)) }
  | mul a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) * s.mem (c % 2 ^ w)) }
  | div a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) / s.mem (c % 2 ^ w)) }
  | and a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (Nat.land (s.mem (b % 2 ^ w)) (s.mem (c % 2 ^ w))) }
  | shiftl a b c, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (s.mem (b % 2 ^ w) * 2 ^ s.mem (c % 2 ^ w)) }
  | not a b, s =>
      some
        { s with
          pc := s.pc + 1
          mem := setCell w s.mem a (2 ^ w - 1 - s.mem (b % 2 ^ w)) }
  | jump l, s => some { s with pc := l }
  | jzero a l, s => some { s with pc := if s.mem (a % 2 ^ w) = 0 then l else s.pc + 1 }
  | jeof l, s => some { s with pc := if s.inp.isEmpty then l else s.pc + 1 }
  | inputLength a, s =>
      some { s with pc := s.pc + 1, mem := setCell w s.mem a s.input.length }
  | inputLoad a b, s =>
      some { s with
        pc := s.pc + 1
        mem := setCell w s.mem a (s.input[s.mem (b % 2 ^ w) % 2 ^ w]?.getD 0) }
  | halt, _ => none
  | read a, s =>
      s.inp.head?.map fun v =>
        { s with pc := s.pc + 1, mem := setCell w s.mem a v, inp := s.inp.tail }
  | write a, s =>
      some { s with pc := s.pc + 1, out := s.out ++ [s.mem (a % 2 ^ w) % 2 ^ w] }

/-- One step of the machine at word length `w`: fetch the instruction
the program counter points at and execute it. The result is `none` if
the machine has halted, which also happens when the program counter has
run past the program. -/
def step (w : ℕ) (p : Program) (s : State) : Option State :=
  p[s.pc]?.bind fun i => i.effect w s

/-- The state after `t` successful transitions at word length `w`, or
`none` if one of those transitions terminates. This auxiliary count does
not include a fetched terminal instruction; `RunsTo` charges that too. -/
def run (w : ℕ) (p : Program) : ℕ → State → Option State
  | 0, s => some s
  | t + 1, s => (step w p s).bind (run w p t)

/-- The initial state on input `x`: program counter zero, all memory
cells zero, the original input array and its sequential tape both `x`,
and the output tape empty. -/
def initState (x : List ℕ) : State where
  pc := 0
  mem := fun _ => 0
  input := x
  inp := x
  out := []

/-- Cost of termination at `s`, when `step w p s = none`: a fetched
terminal instruction costs one, while an out-of-range program counter
costs zero because there is no instruction to execute. -/
def terminalCost (p : Program) (s : State) : ℕ :=
  if s.pc < p.length then 1 else 0

/-- Started on input `x` at word length `w`, the machine executes
exactly `t` instructions and then halts, having written the word `y` to
its output tape. -/
def RunsTo (w : ℕ) (p : Program) (x y : List ℕ) (t : ℕ) : Prop :=
  ∃ (k : ℕ) (s : State), run w p k (initState x) = some s ∧
    step w p s = none ∧ s.out = y ∧ t = k + terminalCost p s

end Lax808846.Ram
end

-- Lax808846.RamComputes
section
namespace Lax808846.RamComputes

open Lax808846.Ram

/-- At word length `w`, on every admissible input `x`, the program halts
within `T x` executed instructions with output `f x`. -/
def ComputesInTime (w : ℕ) (p : Program) (D : Set (List ℕ))
    (f : List ℕ → List ℕ) (T : List ℕ → ℕ) : Prop :=
  ∀ x ∈ D, ∃ t ≤ T x, RunsTo w p x (f x) t

end Lax808846.RamComputes
end

-- Lax321932.TimeBound
section
namespace Lax321932.TimeBound

open Lax321932.WordRAM

/-- Every time-bounded computation of `p` is carried out by one target program within a
constant factor of the time bound. -/
axiom computesInTime_transfer (p : Lax808846.Ram.Program) :
    ∃ (r : ℕ) (q : Program r) (C : ℕ),
      ∀ (w : ℕ) (D : Set (List ℕ)) (f : List ℕ → List ℕ) (T : List ℕ → ℕ),
        Lax808846.RamComputes.ComputesInTime w p D f T →
        ∀ x ∈ D, InputFits w x → (f x).length < 2 ^ (2 * w + 1) →
          ∃ n ≤ C * (T x + 1), ExecutesList (2 * w + 2) q (State.init x) (f x) n

end Lax321932.TimeBound
end

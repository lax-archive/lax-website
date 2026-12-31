-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

-- Lax489179.Algorithms
section
namespace Lax489179.Algorithms

/-- Every random tape terminates, and at least two thirds return a
correct result. `none` means that the computation has not terminated. -/
def CorrectWithin {α : Type} (t : ℕ)
    (result : (Fin t → Bool) → Option α) (correct : α → Prop) : Prop :=
  (∀ r, (result r).isSome = true) ∧
  2 * 2 ^ t ≤ 3 * Nat.card {r : Fin t → Bool //
    ∃ y, result r = some y ∧ correct y}

end Lax489179.Algorithms
end

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine

inductive Move
  | left
  | stay
  | right

def Move.offset : Move → ℤ
  | .left => -1
  | .stay => 0
  | .right => 1

inductive Instruction (tapes symbols states : ℕ)
  | halt (answer : Bool)
  | next (state : Fin states) (write : Fin tapes → Fin symbols)
      (move : Fin tapes → Move)

/-- The added constants ensure a nonempty control and tape set and
three distinct input/blank symbols. -/
structure Machine where
  tapes : ℕ
  symbols : ℕ
  states : ℕ
  transition : Fin (states + 1) → (Fin (tapes + 1) → Fin (symbols + 3)) →
    Bool → Instruction (tapes + 1) (symbols + 3) (states + 1)

structure Config (M : Machine) where
  state : Fin (M.states + 1)
  head : Fin (M.tapes + 1) → ℤ
  tape : Fin (M.tapes + 1) → ℤ → Fin (M.symbols + 3)
  answer : Option Bool

def init (M : Machine) (input : List Bool) : Config M where
  state := 0
  head := fun _ => 0
  tape := fun j z =>
    if j = 0 ∧ 0 ≤ z then
      match input[z.toNat]? with
      | none => 0
      | some false => 1
      | some true => 2
    else 0
  answer := none

/-- A halted configuration is unchanged, allowing a run to be padded. -/
def step (M : Machine) (coin : Bool) (c : Config M) : Config M :=
  match c.answer with
  | some _ => c
  | none =>
    match M.transition c.state (fun j => c.tape j (c.head j)) coin with
    | .halt b => { c with answer := some b }
    | .next q write move =>
      { state := q
        head := fun j => c.head j + (move j).offset
        tape := fun j z => if z = c.head j then write j else c.tape j z
        answer := none }

def run (M : Machine) : (t : ℕ) → (Fin t → Bool) → Config M → Config M
  | 0, _, c => c
  | t + 1, r, c => run M t (fun i => r i.succ) (step M (r 0) c)

def Deterministic (M : Machine) : Prop :=
  ∀ q scanned, M.transition q scanned false = M.transition q scanned true

def DecidesWithin (M : Machine) (input : List Bool) (answer : Prop) (t : ℕ) : Prop :=
  Algorithms.CorrectWithin t (fun r => (run M t r (init M input)).answer)
    (fun b => b = true ↔ answer)

end Lax489179.TuringMachine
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

-- Lax633021.StackMachine
section
namespace Lax633021.StackMachine

open Lax489179.TuringMachine

abbrev Word := List Bool

abbrev Store := ℕ → Word

def input (x : Word) : Store := fun i => if i = 0 then x else []

inductive Op (Q A : Type)
  | jump (q : Q)
  | push (i : ℕ) (b : Bool) (q : Q)
  | pop (i : ℕ) (k : Option Bool → Q)
  | ret (a : A)

structure Code (A : Type) where
  Q : Type
  [finite : Fintype Q]
  start : Q
  instr : Q → Op Q A

attribute [instance] Code.finite

variable {A : Type}

def Op.exec {Q : Type} (s : Store) : Op Q A → A ⊕ (Q × Store)
  | .jump q => .inr (q,s)
  | .push i b q => .inr (q,Function.update s i (b :: s i))
  | .pop i k => .inr (k (s i).head?,Function.update s i (s i).tail)
  | .ret a => .inl a

inductive Run (P : Code A) : P.Q → Store → A → Store → ℕ → Prop
  | done {q s a} (e : (P.instr q).exec s = .inl a) : Run P q s a s 1
  | next {q s r u a z t} (e : (P.instr q).exec s = .inr (r,u))
      (h : Run P r u a z t) : Run P q s a z (t+1)

def Computes (P : Code A) (s : Store) (a : A) (z : Store) (t : ℕ) :=
  ∃ k ≤ t, Run P P.start s a z k

end Lax633021.StackMachine
end

-- Lax633021.BitComputations
section
namespace Lax633021.BitComputations

open StackMachine Lax489179.TuringMachine

variable {I : Type}

def Poly (B f : I → ℕ) := ∃ c : ℕ, ∀ i, f i ≤ (B i+2)^c

def Fast (B : I → ℕ) (x y : I → Word) :=
  Poly B (fun i => (x i).length) ∧
    ∃ (P : Code Unit) (c : ℕ), ∀ i, Computes P (input (x i)) () (input (y i)) ((B i+2)^c)

end Lax633021.BitComputations
end

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def Satisfiable (F : Formula) : Prop :=
  ∃ assignment : Fin F.numVars → Bool,
    ∀ clause ∈ F.clauses, ∃ literal ∈ clause, assignment literal.1 = literal.2

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

def encodeNat (n : ℕ) : List Bool := List.replicate n true ++ [false]

def encodeLiteral {n : ℕ} (literal : Literal n) : List Bool :=
  encodeNat literal.1.val ++ [literal.2]

def encodeClause {n : ℕ} (clause : Clause n) : List Bool :=
  encodeNat clause.length ++ clause.flatMap encodeLiteral

def encode (F : Formula) : List Bool :=
  encodeNat F.numVars ++ encodeNat F.clauses.length ++ F.clauses.flatMap encodeClause

end Lax489179.Satisfiability
end

-- Lax633021.WeakETH
section
namespace Lax633021.WeakETH

open Lax489179.Satisfiability Lax489179.TuringMachine

def size (F : Formula) : ℕ := F.numVars + F.clauses.length

/-- Decision in time $2^{O(s^a)}$ on formulas of width at most 3. -/
def DecidesIn (M : Machine) (a : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ F : Formula, WidthAtMost 3 F →
    ∃ t : ℕ, (t : ℝ) ≤ Real.rpow 2 (c * Real.rpow (size F + 1 : ℝ) a) ∧
      DecidesWithin M (encode F) (Satisfiable F) t

def SolvableUpTo (a : ℝ) : Prop :=
  ∃ M, Deterministic M ∧ ∀ η : ℝ, 0 < η → DecidesIn M (a + η)

end Lax633021.WeakETH
end

-- Lax633021.SATParser
section
namespace Lax633021.SATParser

open Lax489179.Satisfiability WeakETH BitComputations

abbrev Input := {P : Formula // WidthAtMost 3 P}

def empty (P : Formula) := P.clauses.any List.isEmpty

end Lax633021.SATParser
end

-- Lax560851.StructuralPresentation
section
namespace Lax560851.StructuralPresentation

universe u

/-- The universal shape of structurally finite data. -/
inductive Raw where
  | nat : Nat → Raw
  | pair : Raw → Raw → Raw
  deriving DecidableEq

namespace Raw

end Raw

/-- An encoder into the universal shape and a partial inverse. -/
structure Presentation (α : Type u) where
  toRaw : α → Raw
  fromRaw : Raw → Option α

/-- Package an injective structural map as a low-level presentation by
choosing a preimage on its range. This construction certifies no complexity
or constructor-structurality property of the supplied map. -/
noncomputable def presentationOf {α : Type u} (f : α → Raw) : Presentation α := by
  classical
  exact {
    toRaw := f
    fromRaw := fun raw =>
      if h : ∃ x, f x = raw then some (Classical.choose h) else none
  }

namespace Presentation

/-- Distinct values have distinct structural representations. -/
def Faithful {α : Type u} (P : Presentation α) : Prop :=
  Function.Injective P.toRaw

end Presentation

end Lax560851.StructuralPresentation
end

-- Lax560851.WordArena
section
namespace Lax560851.WordArena

open Lax560851.StructuralPresentation

universe u

/-- A finite array of unbounded natural-number words. -/
abbrev WordMemory := Array Nat

/-- A closed word array together with its distinguished root address. -/
structure WordImage where
  memory : WordMemory
  root : Nat
  deriving DecidableEq

namespace WordImage

/-- The distinguished Lax808846 input tape: root, followed by all arena words. -/
def toInput (I : WordImage) : List Nat := I.root :: I.memory.toList

/-- Tag of a natural-payload block. -/
def natTag : Nat := 0

/-- Tag of a binary-pair block. -/
def pairTag : Nat := 1

end WordImage

/-- Append the postorder arena of a raw value and return its root address. -/
def encodeInto : Raw → WordMemory → WordMemory × Nat
  | .nat payload, memory =>
      let address := memory.size
      (memory.push WordImage.natTag |>.push payload |>.push 0, address)
  | .pair left right, memory =>
      let (memory, leftAddress) := encodeInto left memory
      let (memory, rightAddress) := encodeInto right memory
      let address := memory.size
      (memory.push WordImage.pairTag |>.push leftAddress |>.push rightAddress, address)

/-- Distinguished closed postorder arena of a structural value. -/
def encodeRaw (raw : Raw) : WordImage :=
  let (memory, root) := encodeInto raw #[]
  { memory, root }

/-- Distinguished arena of a value through a named structural presentation. -/
def encode {α : Type u} (P : Presentation α) (x : α) : WordImage :=
  encodeRaw (P.toRaw x)

end Lax560851.WordArena
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

/-- The bit-size of a finite list of natural numbers. -/
def bitSize (x : List ℕ) : ℕ :=
  (encode x).length

end Lax759944.BinaryWordEncoding
end

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem

open scoped NNReal

open Lax560851.StructuralPresentation Lax560851.WordArena

open Lax759944.BinaryWordEncoding

inductive Direction
  | minimize
  | maximize

structure Problem (Instance Solution : Type*) where
  direction : Direction
  feasible : Instance → Solution → Prop
  value : Instance → Solution → ℝ≥0
  input : Presentation Instance
  output : Solution → List ℕ
  input_faithful : input.Faithful
  output_injective : Function.Injective output

variable {Instance Solution : Type*}

def inputWords (problem : Problem Instance Solution) (x : Instance) : List ℕ :=
  (encode problem.input x).toInput

def inputSize (problem : Problem Instance Solution) (x : Instance) : ℕ :=
  bitSize (inputWords problem x)

end Lax213208.OptimizationProblem
end

-- Lax560851.StructuralCombinators
section
namespace Lax560851.StructuralCombinators

open Lax560851.StructuralPresentation

open Lax560851.StructuralPresentation.Presentation

universe u v

namespace Raw

end Raw

/-- Structural presentation of natural numbers. -/
def nat : Presentation Nat where
  toRaw := .nat
  fromRaw
    | .nat n => some n
    | _ => none

/-- Structural presentation of a product. -/
def prod {α : Type u} {β : Type v} (A : Presentation α) (B : Presentation β) :
    Presentation (α × β) where
  toRaw x := .pair (A.toRaw x.1) (B.toRaw x.2)
  fromRaw
    | .pair a b =>
        match A.fromRaw a with
        | none => none
        | some x =>
            match B.fromRaw b with
            | none => none
            | some y => some (x, y)
    | _ => none

/-- Universal structural representation of a list. -/
def listToRaw {α : Type u} (P : Presentation α) : List α → StructuralPresentation.Raw
  | [] => .nat 0
  | x :: xs => .pair (P.toRaw x) (listToRaw P xs)

end Lax560851.StructuralCombinators
end

-- Lax213208.AlgorithmInput
section
namespace Lax213208.AlgorithmInput

open OptimizationProblem

open Lax560851.WordArena Lax560851.StructuralCombinators

variable {Instance Solution : Type*}

def inputTape (problem : Problem Instance Solution)
    (precision : Option ℕ) (x : Instance) : List ℕ :=
  match precision with
  | none => inputWords problem x
  | some k => (encode (prod nat problem.input) (k, x)).toInput

end Lax213208.AlgorithmInput
end

-- Lax213208.Approximation
section
namespace Lax213208.Approximation

open OptimizationProblem

variable {Instance Solution : Type*}

def IsApproximation (problem : Problem Instance Solution)
    (r : ℝ) (x : Instance) (y : Solution) : Prop :=
  1 ≤ r ∧ problem.feasible x y ∧ ∀ z, problem.feasible x z →
    match problem.direction with
    | .minimize => (problem.value x y : ℝ) ≤ r * problem.value x z
    | .maximize => (problem.value x z : ℝ) ≤ r * problem.value x y

end Lax213208.Approximation
end

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime

open Lax808846.Ram

open Lax759944.BinaryWordEncoding

/-- Every entry of `x` is representable by a word of `w` bits. -/
def FitsInWords (w : ℕ) (x : List ℕ) : Prop :=
  ∀ a ∈ x, a < 2 ^ w

end Lax759944.RamPolytime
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

-- Lax213208.Programs
section
namespace Lax213208.Programs

open Lax808846.Ram Lax808846.RamComputes Lax759944.RamPolytime

abbrev Program := Lax808846.Ram.Program

def Returns (alg : Program) (input output : List ℕ) : Prop :=
  ∃ width : ℕ, ∀ w ≥ width, ∃ steps, RunsTo w alg input output steps

def RunsWithin (alg : Program) (input output : List ℕ) (bound : ℕ) : Prop :=
  FitsInWords bound (input.length :: input) ∧
    ∀ w ≥ bound, ComputesInTime w alg {input} (fun _ => output) (fun _ => bound)

end Lax213208.Programs
end

-- Lax213208.RApproximation
section
namespace Lax213208.RApproximation

open OptimizationProblem Approximation AlgorithmInput Programs

variable {Instance Solution : Type*} {problem : Problem Instance Solution}

def Approximates (alg : Program) (inputs : Set Instance) (r : ℝ)
    (precision : Option ℕ := none) : Prop :=
  1 ≤ r ∧ ∀ x ∈ inputs, ∃ y,
    Returns alg (inputTape problem precision x) (problem.output y) ∧
    IsApproximation problem r x y

end Lax213208.RApproximation
end

-- Lax213208.RunningTime
section
namespace Lax213208.RunningTime

open OptimizationProblem AlgorithmInput Programs

variable {Instance Solution : Type*} {problem : Problem Instance Solution}

def RunsInTime (alg : Program) (inputs : Set Instance) (time : ℕ → ℕ)
    (precision : Option ℕ := none) : Prop :=
  ∀ x ∈ inputs, ∃ output,
    RunsWithin alg (inputTape problem precision x) output (time (inputSize problem x))

def PolynomialTime (alg : Program) (inputs : Set Instance)
    (precision : Option ℕ := none) : Prop :=
  ∃ c d : ℕ, 0 < c ∧ 0 < d ∧
    RunsInTime (problem := problem) alg inputs (fun n => c * (n + 2) ^ d) precision

end Lax213208.RunningTime
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

end Lax633021.GraphClasses
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

end Lax956329.Instances
end

-- Lax956329.LexicographicPower
section
namespace Lax956329.LexicographicPower

open Instances Lax434930.PolynomialTime

def product {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W) : SimpleGraph (V × W) where
  Adj x y := G.Adj x.1 y.1 ∨ (x.1 = y.1 ∧ H.Adj x.2 y.2)
  symm := ⟨fun _ _ h => h.elim (fun a => Or.inl a.symm) (fun ⟨a, b⟩ => Or.inr ⟨a.symm, b.symm⟩)⟩
  loopless := ⟨fun x h => h.elim (G.loopless.irrefl x.1) (fun h => H.loopless.irrefl x.2 h.2)⟩

def Vertex (V : Type) : ℕ → Type
  | 0 => Unit
  | p + 1 => V × Vertex V p

def graph {V : Type} (G : SimpleGraph V) : (p : ℕ) → SimpleGraph (Vertex V p)
  | 0 => ⊥
  | p + 1 => product G (graph G p)

end Lax956329.LexicographicPower
end

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision

open Instances

abbrev Edge (K : Graph) := {p : Fin K.n × Fin K.n // p.1 < p.2 ∧ K.graph.Adj p.1 p.2}

abbrev Vertex (K : Graph) (l : ℕ) := Fin K.n ⊕ (Edge K × Fin (2 * l))

/-- Orient every old edge from its smaller endpoint to its larger one. -/
def forward (K : Graph) (l : ℕ) : Vertex K l → Vertex K l → Prop
  | .inl u, .inl v => l = 0 ∧ K.graph.Adj u v
  | .inl u, .inr (e, i) => u = e.val.1 ∧ i.val = 0
  | .inr (e, i), .inl v => v = e.val.2 ∧ i.val + 1 = 2 * l
  | .inr (e, i), .inr (f, j) => e = f ∧ i.val + 1 = j.val

def graph (K : Graph) (l : ℕ) : SimpleGraph (Vertex K l) := SimpleGraph.fromRel (forward K l)

end Lax956329.Subdivision
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses

open Lax956329 Lax956329.Instances Lax633021.GraphClasses

noncomputable def edgeCount (F : Graph) : ℕ := Nat.card (Subdivision.Edge F)

noncomputable def rounds (a : ℚ) (F : Graph) : ℕ :=
  ⌈Real.rpow (edgeCount F) a⌉₊

def powerClass (a : ℚ) : GraphClass :=
  fun _ => {G | ∃ (F : Graph) (k : ℕ), 0 < edgeCount F ∧ 0 < k ∧
    Nonempty (G ↪g LexicographicPower.graph (Subdivision.graph F (rounds a F)) k)}

end Lax633021.PowerClasses
end

-- Lax633021.Amplification
section
namespace Lax633021.Amplification
end Lax633021.Amplification
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A finite graph with rational vertex weights. -/
structure Instance where
  order : ℕ
  graph : SimpleGraph (Fin order)
  weights : Fin order → ℚ

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

end Lax633021.WeightedIndependentSet
end

-- Lax633021.IndependentSetEncoding
section
namespace Lax633021.IndependentSetEncoding

open WeightedIndependentSet

open Lax560851.StructuralPresentation Lax560851.StructuralCombinators

open Lax759944.BinaryWordEncoding (bitSize)

open scoped Classical

/-- Canonical sign, absolute numerator, and denominator of a rational. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

/-- The length-`n` membership vector of the selected independent set. -/
def encodeOutput {n : ℕ} (I : Finset (Fin n)) : List ℕ :=
  List.ofFn fun v => if v ∈ I then 1 else 0

/-- Canonical graph-and-weight packet, without the accuracy parameter. -/
noncomputable abbrev encodeInstance {n : ℕ} (G : SimpleGraph (Fin n))
    (w : Fin n → ℚ) : List ℕ :=
  [n] ++ (List.ofFn fun u => List.ofFn fun v =>
    if G.Adj u v then 1 else 0).flatten ++
    (List.ofFn w).flatMap encodeRational

/-- Equal-length blocks can be separated without interpreting their contents. -/
private theorem blocks_injective {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (injective : Function.Injective f) :
    ∀ xs ys : List α, xs.length = ys.length → xs.flatMap f = ys.flatMap f → xs = ys
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => nomatch h
  | _ :: _, [], h, _ => nomatch h
  | x :: xs, y :: ys, hlength, h =>
      let fields := List.append_inj h ((length x).trans (length y).symm)
      congrArg₂ List.cons (injective fields.1)
        (blocks_injective f k length injective xs ys (Nat.succ.inj hlength) fields.2)

private theorem blocks_length {α β : Type*} (f : α → List β) (k : ℕ)
    (length : ∀ a, (f a).length = k) (xs : List α) :
    (xs.flatMap f).length = xs.length * k :=
  calc
    (xs.flatMap f).length = (xs.map fun a => (f a).length).sum := List.length_flatMap
    _ = (xs.map fun _ => k).sum := congrArg (fun g => (xs.map g).sum) (funext length)
    _ = (List.replicate xs.length k).sum := congrArg List.sum List.map_const
    _ = xs.length * k := List.sum_replicate _ _

private theorem flag_injective (p q : Prop) [Decidable p] [Decidable q]
    (h : (if p then 1 else 0 : ℕ) = if q then 1 else 0) : p ↔ q :=
  ⟨fun hp => not_not.mp (fun hq => Nat.one_ne_zero
      ((if_pos hp).symm.trans (h.trans (if_neg hq)))),
   fun hq => not_not.mp (fun hp => Nat.one_ne_zero
      ((if_pos hq).symm.trans (h.symm.trans (if_neg hp))))⟩

private theorem signed_integer_injective : ∀ a b : ℤ,
    (if a < 0 then 1 else 0 : ℕ) = (if b < 0 then 1 else 0) →
    a.natAbs = b.natAbs → a = b
  | .ofNat _, .ofNat _, _, habs => congrArg Int.ofNat habs
  | .negSucc _, .negSucc _, _, habs => congrArg Int.negSucc (Nat.succ.inj habs)
  | .ofNat a, .negSucc b, hsign, _ => False.elim (Nat.zero_ne_one
      ((if_neg (not_lt.mpr (Int.natCast_nonneg a))).symm.trans
        (hsign.trans (if_pos (Int.negSucc_lt_zero b)))))
  | .negSucc a, .ofNat b, hsign, _ => False.elim (Nat.one_ne_zero
      ((if_pos (Int.negSucc_lt_zero a)).symm.trans
        (hsign.trans (if_neg (not_lt.mpr (Int.natCast_nonneg b))))))

private theorem rational_injective : Function.Injective encodeRational :=
  fun a b h =>
    let fields := List.cons.inj h
    let rest := List.cons.inj fields.2
    Rat.ext (signed_integer_injective a.num b.num fields.1 rest.1)
      (List.cons.inj rest.2).1

private theorem matrix_blocks {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u v => if G.Adj u v then 1 else 0).flatMap List.ofFn :=
  (congrArg List.flatten (List.map_ofFn (f := fun (u v : Fin n) => (if G.Adj u v then 1 else 0 : ℕ))
    (g := fun f : Fin n → ℕ => List.ofFn f))).symm

private theorem matrix_length {n : ℕ} (G : SimpleGraph (Fin n)) :
    (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten.length = n*n :=
  (congrArg List.length (matrix_blocks G)).trans
    ((blocks_length List.ofFn n (fun _ => List.length_ofFn) _).trans
      (congrArg (· * n) List.length_ofFn))

private theorem matrix_injective {n : ℕ} (G H : SimpleGraph (Fin n))
    (h : (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten =
      (List.ofFn fun u => List.ofFn fun v => if H.Adj u v then 1 else 0).flatten) : G = H :=
  let rows := blocks_injective List.ofFn n (fun _ => List.length_ofFn)
    List.ofFn_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm)
    ((matrix_blocks G).symm.trans (h.trans (matrix_blocks H)))
  SimpleGraph.ext (funext fun u => funext fun v => propext
    (flag_injective _ _ (congrFun (congrFun (List.ofFn_injective rows) u) v)))

private theorem weights_injective {n : ℕ} (w z : Fin n → ℚ)
    (h : (List.ofFn w).flatMap encodeRational = (List.ofFn z).flatMap encodeRational) : w = z :=
  List.ofFn_injective (blocks_injective encodeRational 3 (fun _ => rfl)
    rational_injective _ _ (List.length_ofFn.trans List.length_ofFn.symm) h)

/-- The canonical packet determines all three mathematical instance fields. -/
private theorem encodeInstance_injective : Function.Injective
    (fun x : Instance => encodeInstance x.graph x.weights) :=
  fun x y h =>
    let order : x.order = y.order := (List.cons.inj h).1
    match x, y, order, h with
    | ⟨n,G,w⟩, ⟨_,H,z⟩, rfl, h =>
      let fields := List.append_inj (List.cons.inj h).2
        ((matrix_length G).trans (matrix_length H).symm)
      congrArg₂ (Instance.mk n) (matrix_injective G H fields.1) (weights_injective w z fields.2)

private theorem list_injective :
    ∀ xs ys : List ℕ, listToRaw nat xs = listToRaw nat ys → xs = ys
  | [], [], _ => rfl
  | [], _ :: _, h => nomatch h
  | _ :: _, [], h => nomatch h
  | _ :: xs, _ :: ys, h =>
      let fields := Lax560851.StructuralPresentation.Raw.pair.inj h
      congrArg₂ List.cons (Lax560851.StructuralPresentation.Raw.nat.inj fields.1)
        (list_injective xs ys fields.2)

/-- The standard structural-list representation of a weighted graph. -/
noncomputable def input : Presentation Instance :=
  presentationOf (fun x => listToRaw nat (encodeInstance x.graph x.weights))

/-- Distinct mathematical instances have distinct structural representations. -/
theorem input_faithful : input.Faithful :=
  fun _ _ h => encodeInstance_injective (list_injective _ _ h)

/-- A solution is written as its membership vector. -/
def output (s : Solution) : List ℕ := encodeOutput s.2

/-- The vector's length and entries determine its ambient set and vertices. -/
theorem output_injective : Function.Injective output :=
  fun ⟨n,_I⟩ ⟨m,J⟩ h =>
    let order : n = m := List.length_ofFn.symm.trans
      ((congrArg List.length h).trans List.length_ofFn)
    match m, order, J, h with
    | _, rfl, _J, h =>
      congrArg (Sigma.mk n) (Finset.ext (fun v => flag_injective _ _
        (congrFun (List.ofFn_injective h) v)))

end Lax633021.IndependentSetEncoding
end

-- Lax633021.MaxWeightIndependentSet
section
namespace Lax633021

open GraphClasses WeightedIndependentSet

open Lax213208.OptimizationProblem

namespace MaxWeightIndependentSet

/-- A feasible solution is an independent set of the instance graph. -/
def IsFeasible (x : Instance) (s : Solution) : Prop :=
  ∃ I : Finset (Fin x.order), s = ⟨x.order, I⟩ ∧
    x.graph.IsIndepSet (I : Set (Fin x.order))

/-- Total weight, clipped at zero to meet the nonnegative-objective convention. -/
def objectiveValue (x : Instance) (s : Solution) : NNReal :=
  if h : s.1 = x.order then
    Real.toNNReal (weight x.weights (h ▸ s.2))
  else 0

end MaxWeightIndependentSet

/-- The mathematical optimization problem with its fixed canonical representations. -/
noncomputable def MaxWeightIndependentSet : Problem Instance Solution where
  direction := .maximize
  feasible := MaxWeightIndependentSet.IsFeasible
  value := MaxWeightIndependentSet.objectiveValue
  input := IndependentSetEncoding.input
  output := IndependentSetEncoding.output
  input_faithful := IndependentSetEncoding.input_faithful
  output_injective := IndependentSetEncoding.output_injective

end Lax633021
end

-- Lax633021.MISReduction
section
namespace Lax633021.MISReduction

open PowerClasses Amplification WeakETH Lax633021 Lax633021.GraphClasses

open Lax213208.RApproximation Lax213208.RunningTime

def unitInstances (C : GraphClass) : Set WeightedIndependentSet.Instance :=
  {x | x.graph ∈ C x.order ∧ ∀ v, x.weights v = 1}

def HasApproximation (C : GraphClass) (ρ : ℝ) : Prop :=
  ∃ alg precision,
    Approximates (problem := MaxWeightIndependentSet) alg (unitInstances C) ρ precision ∧
    PolynomialTime (problem := MaxWeightIndependentSet) alg (unitInstances C) precision

end Lax633021.MISReduction
end

-- Lax633021.UnitCall
section
namespace Lax633021.UnitCall

open Lax633021 WeightedIndependentSet GraphClasses MISReduction

open Lax213208.Programs Lax213208.AlgorithmInput Lax213208.RunningTime

open Lax489179.Satisfiability BitComputations StackMachine

open scoped Classical

noncomputable def adjacency (x : Instance) : Word :=
  (List.ofFn fun i => List.ofFn fun j => decide (x.graph.Adj i j)).flatten

noncomputable def request (x : Instance) := encodeNat x.order ++ adjacency x

end Lax633021.UnitCall
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles

open Lax489179.Satisfiability Lax956329.Instances PowerClasses

open scoped Classical

abbrev Row (P : Formula) := Fin P.clauses.length

abbrev Position (P : Formula) := Fin (P.clauses.length * 3)

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

def pad {n : ℕ} (c : Clause n) (h : c ≠ []) : Fin 3 → Literal n :=
  match c with
  | [] => False.elim (h rfl)
  | [x] => ![x,x,x]
  | [x,y] => ![x,y,y]
  | x :: y :: z :: _ => ![x,y,z]

def row {P : Formula} (v : Position P) : Row P :=
  (finProdFinEquiv (m := P.clauses.length) (n := 3) |>.symm v).1

def label {P : Formula} (h : NonemptyRows P) (v : Position P) : Literal P.numVars :=
  pad (P.clauses.get (row v)) (h (row v)) (finProdFinEquiv.symm v).2

def graph (P : Formula) (h : NonemptyRows P) : Graph where
  n := P.clauses.length * 3
  graph :=
    { Adj := fun u v => u ≠ v ∧
        (row (P := P) u = row (P := P) v ∨
          ((label h u).1 = (label h v).1 ∧ (label h u).2 ≠ (label h v).2))
      symm := ⟨fun _ _ a => ⟨a.1.symm, a.2.imp Eq.symm (fun b => ⟨b.1.symm, b.2.symm⟩)⟩⟩
      loopless := ⟨fun _ a => a.1 rfl⟩ }

noncomputable def occurrences (P : Formula) (x : Fin P.numVars) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, l.1 = x

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

end Lax633021.ClauseTriangles
end

-- Lax633021.GapTest
section
namespace Lax633021.GapTest

open Lax489179.Satisfiability Lax956329 Lax633021 WeightedIndependentSet

open ClauseTriangles PowerClasses MISReduction

def Numbered (F : Instances.Graph) (r k : ℕ) (x : Instance) : Prop :=
  Nonempty (x.graph ≃g LexicographicPower.graph (Subdivision.graph F r) k) ∧
  ∀ v, x.weights v = 1

end Lax633021.GapTest
end

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

def cost (q : ℕ) := (q+1)^3

end Lax633021.BooleanBlocks
end

-- Lax633021.ClauseLayout
section
namespace Lax633021.ClauseLayout
end Lax633021.ClauseLayout
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

def loss (d : ℕ) := 2 ^ (3 * d * d)

end Lax633021.TensorTest
end

-- Lax633021.GridIdentities
section
namespace Lax633021.GridIdentities
end Lax633021.GridIdentities
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap

open TensorTest GridIdentities

open scoped Classical

variable {X K I J : Type} [Field K] {d : ℕ}

variable [Fintype X]

variable [Fintype I] [Fintype J]

def factor (q d L : ℕ) := 2^d*((L+d+q)*loss d+1)

end Lax633021.GridGap
end

-- Lax633021.GridSwitch
section
namespace Lax633021.GridSwitch
end Lax633021.GridSwitch
end

-- Lax633021.FormulaGrid
section
namespace Lax633021.FormulaGrid
end Lax633021.FormulaGrid
end

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks
end Lax633021.LineChecks
end

-- Lax633021.PointChecks
section
namespace Lax633021.PointChecks

open LineChecks FormulaGrid GridGap GridSwitch TensorTest ClauseLayout

open ClauseTriangles Lax489179.Satisfiability

variable {X K I J : Type} [Field K] {d : ℕ}

def charge (q d m t : ℕ) :=
  let area := 3^d*q^2
  m*area + t*(d*area+1+d*q)

def loss (q d : ℕ) :=
  factor q d (3+q^2) * charge q d (1+3*(2*d+1)) (6+3*(2*d))

end Lax633021.PointChecks
end

-- Lax633021.LocalBlocks
section
namespace Lax633021.LocalBlocks

open TensorTest GridGap GridSwitch FormulaGrid PointChecks BooleanBlocks

open scoped Classical

variable {X K : Type} {d : ℕ}

variable [Field K] [Fintype K]

def addends (s b : ℕ) := 1+s*(b+1)

def readSize (k : ℕ) := addends k 1

def compareSize (k a b : ℕ) := cost k*(a+b+1)+1

def lineSize (d q k : ℕ) :=
  d*(q*compareSize k (readSize k) (addends q (readSize k+2)))

def equationSize (q k : ℕ) :=
  5*readSize k + 10 + addends q (readSize k+2)

def blockSize (d q k : ℕ) :=
  (1+3*(2*d+1))*lineSize d q k + (6+3*(2*d))*
    (d*lineSize d q k +
      (compareSize k (equationSize q k) (addends d (readSize k)) +
        d*(q*compareSize k (readSize k) 1)))

end Lax633021.LocalBlocks
end

-- Lax633021.GridCNF
section
namespace Lax633021.GridCNF

open LocalBlocks ClauseTriangles Lax489179.Satisfiability

def labels (d : ℕ) := (1+3*(2*d+1))+(6+3*(2*d))*d

def rows (d q k : ℕ) := blockSize d q k+1

def degree (d q k : ℕ) := (1+d*q)*rows d q k

def inverse (d q k : ℕ) := rows d q k * PointChecks.loss q d

def Result (P Q : Formula) (d q k : ℕ) :=
  WidthAtMost 3 Q ∧ NonemptyRows Q ∧ 0 < Q.clauses.length ∧
  Q.numVars ≤ q^d * (labels d*k+blockSize d q k) ∧
  q^d ≤ Q.clauses.length ∧ Q.clauses.length ≤ q^d * rows d q k ∧
  (∀ v, (occurrences Q v).card ≤ degree d q k) ∧
  (Satisfiable P → Satisfiable Q) ∧
  (¬ Satisfiable P → ∀ a, Q.clauses.length ≤
    inverse d q k * (Q.clauses.length - (satisfied Q a).card))

end Lax633021.GridCNF
end

-- Lax633021.GridScale
section
namespace Lax633021.GridScale

open Lax489179.Satisfiability WeakETH GridCNF ClauseTriangles

def side (d : ℕ) := 4*2^(d^2)

def Scale (s d q : ℕ) :=
  0 < d ∧ 2^((d-1)^3) ≤ s+1 ∧ s+1 ≤ 2^(d^3) ∧
    q.Prime ∧ 4*side d < q ∧ q ≤ 8*side d

end Lax633021.GridScale
end

-- Lax633021.WeakGap
section
namespace Lax633021.WeakGap

open GridScale GridCNF ClauseTriangles GapTest WeakETH Lax489179.Satisfiability

def occurrence (d q : ℕ) := degree d q q

def denominator (d q : ℕ) := inverse d q q + 2

def multiple (R d q : ℕ) :=
  (R+1)*(3*(2+3*occurrence d q)+1)*denominator d q

end Lax633021.WeakGap
end

-- Lax633021.PowerPlan
section
namespace Lax633021.PowerPlan

open Lax489179.Satisfiability Lax633021.WeightedIndependentSet

open ClauseTriangles GridCNF GridScale WeakETH WeakGap GapTest MISReduction PowerClasses

open SATParser BitComputations

def source (p : Input) : Formula :=
  if empty p.val then ⟨size p.val,[]⟩ else p.val

structure Target (a : ℚ) (R : ℕ) (p : Input) where
  d : ℕ
  q : ℕ
  scale : Scale (size p.val) d q
  Q : Formula
  result : Result (source p) Q d q q
  h : NonemptyRows Q
  x : Instance
  numbered : let F := graph Q h
             let r := rounds a F
             Numbered F r (multiple R d q*r) x

abbrev Family (a : ℚ) (R : ℕ) := ∀ p : Input, Target a R p

variable {a : ℚ} {R : ℕ}

noncomputable def threshold {p : Input} (t : Target a R p) :=
  let F := graph t.Q t.h
  let r := rounds a F
  (r*edgeCount F + t.Q.clauses.length)^(multiple R t.d t.q*r)

def budget (g : Family a R) (p : Input) := size p.val + (g p).x.order

def Generates (g : Family a R) :=
  Fast (budget g) (fun p => encode p.val)
    (fun p => encodeNat (threshold (g p)) ++ UnitCall.request (g p).x)

axiom solve (a : ℚ) (ha : 0 < a) (ha' : a < 1) (ρ : ℝ)
    (g : Family a ⌈ρ⌉₊) (gen : Generates g)
    (algorithm : HasApproximation (powerClass a) ρ) : SolvableUpTo a

end Lax633021.PowerPlan
end

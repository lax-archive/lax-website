-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Order.Ring.Rat
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Computability.Partrec
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Lattice.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.List.Basic
import Mathlib.Data.NNRat.BigOperators
import Mathlib.Data.NNRat.Defs
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Logic.Relation
import Mathlib.Tactic.DeriveFintype

-- Lax434175.Kernels
section
namespace Lax434175.Kernels

/-- A machine model: instances, schedules, and the accessors through which
constraints and objectives read a schedule. -/
structure Kernel where
  /-- The instances of the machine model. -/
  Inst : Type
  /-- The number of jobs of an instance. -/
  jobs : Inst → ℕ
  /-- The release date of a job. -/
  release : (x : Inst) → Fin (jobs x) → ℕ
  /-- The schedules of an instance. -/
  Sched : Inst → Type
  /-- The feasibility conditions of the machine model itself. -/
  feasible : (x : Inst) → Sched x → Prop
  /-- The time at which a job starts. -/
  start : (x : Inst) → Sched x → Fin (jobs x) → NNRat
  /-- The time at which a job completes. -/
  completion : (x : Inst) → Sched x → Fin (jobs x) → NNRat

end Lax434175.Kernels
end

-- Lax434175.Modules
section
namespace Lax434175.Modules

open Lax434175.Kernels

/-- A field whose values add data to an instance and a constraint on its
schedules. -/
structure Module (K : Kernel) where
  Value : Type
  /-- The data a value adds to an instance. -/
  Data : Value → K.Inst → Type
  /-- The condition a value imposes on an instance and its data. -/
  admits : (v : Value) → (x : K.Inst) → Data v x → Prop
  /-- The constraint a value imposes on the schedules. -/
  constraint : (v : Value) → (x : K.Inst) → Data v x → K.Sched x → Prop
  /-- `le v w`: the value `v` is a special case of `w`. -/
  le : Value → Value → Bool
  /-- Data of a value read as data of a more general value. -/
  embed : {v w : Value} → le v w = true → (x : K.Inst) → Data v x → Data w x

/-- Reading data with a more general value keeps it admissible and does not
change the constraint. -/
structure Module.Sound {K : Kernel} (M : Module K) : Prop where
  admits : ∀ (v w : M.Value) (h : M.le v w = true) (x : K.Inst) (d : M.Data v x),
    M.admits v x d → M.admits w x (M.embed h x d)
  constraint : ∀ (v w : M.Value) (h : M.le v w = true) (x : K.Inst) (d : M.Data v x)
    (σ : K.Sched x), M.admits v x d →
      (M.constraint w x (M.embed h x d) σ ↔ M.constraint v x d σ)

/-- A field whose values add data to an instance and determine the cost of a
schedule. -/
structure Objective (K : Kernel) where
  Value : Type
  /-- The data a value adds to an instance. -/
  Data : Value → K.Inst → Type
  /-- The condition a value imposes on an instance and its data. -/
  admits : (v : Value) → (x : K.Inst) → Data v x → Prop
  /-- The cost of a schedule. -/
  cost : (v : Value) → (x : K.Inst) → Data v x → K.Sched x → ℚ
  /-- `le v w`: the value `v` is a special case of `w`. -/
  le : Value → Value → Bool
  /-- Data of a value read as data of a more general value. -/
  embed : {v w : Value} → le v w = true → (x : K.Inst) → Data v x → Data w x

/-- Reading data with a more general value keeps it admissible and does not
change the cost. -/
structure Objective.Sound {K : Kernel} (O : Objective K) : Prop where
  admits : ∀ (v w : O.Value) (h : O.le v w = true) (x : K.Inst) (d : O.Data v x),
    O.admits v x d → O.admits w x (O.embed h x d)
  cost : ∀ (v w : O.Value) (h : O.le v w = true) (x : K.Inst) (d : O.Data v x)
    (σ : K.Sched x), O.cost w x (O.embed h x d) σ = O.cost v x d σ

end Lax434175.Modules
end

-- Lax434175.Problems
section
namespace Lax434175.Problems

/-- A minimization problem. -/
structure Problem where
  /-- The instances. -/
  Inst : Type
  /-- The candidate solutions of an instance. -/
  Sched : Inst → Type
  /-- Which candidate solutions are feasible. -/
  feasible : (x : Inst) → Sched x → Prop
  /-- The cost of a candidate solution. -/
  cost : (x : Inst) → Sched x → ℚ

/-- The data of an embedding of `A` into `B`: a map on instances and
translations of solutions in both directions. -/
structure Embedding (A B : Problem) where
  map : A.Inst → B.Inst
  forth : (x : A.Inst) → A.Sched x → B.Sched (map x)
  back : (x : A.Inst) → B.Sched (map x) → A.Sched x

/-- Some feasible solution of the instance has cost at most the threshold. -/
def Problem.Decides (P : Problem) (x : P.Inst) (D : ℚ) : Prop :=
  ∃ σ, P.feasible x σ ∧ P.cost x σ ≤ D

end Lax434175.Problems
end

-- Lax434175.Assembly
section
namespace Lax434175.Assembly

open Lax434175.Problems Lax434175.Kernels Lax434175.Modules

/-- The fields from which problems over a kernel are assembled. -/
structure Family (K : Kernel) where
  /-- The names of the constraint fields. -/
  ModuleName : Type
  module : ModuleName → Module K
  objective : Objective K

/-- A choice of one value in every field. -/
structure Spec {K : Kernel} (F : Family K) where
  module : (i : F.ModuleName) → (F.module i).Value
  objective : F.objective.Value

/-- An instance of the problem described by a specification. -/
structure Inst {K : Kernel} (F : Family K) (s : Spec F) where
  base : K.Inst
  data : (i : F.ModuleName) → (F.module i).Data (s.module i) base
  admitted : ∀ i, (F.module i).admits (s.module i) base (data i)
  objectiveData : F.objective.Data s.objective base
  objectiveAdmitted : F.objective.admits s.objective base objectiveData

/-- The problem described by a specification. -/
def problem {K : Kernel} (F : Family K) (s : Spec F) : Problem where
  Inst := Inst F s
  Sched x := K.Sched x.base
  feasible x σ :=
    K.feasible x.base σ ∧ ∀ i, (F.module i).constraint (s.module i) x.base (x.data i) σ
  cost x σ := F.objective.cost s.objective x.base x.objectiveData σ

/-- Field-wise comparison of specifications. -/
def Spec.le {K : Kernel} {F : Family K} (s t : Spec F) : Prop :=
  (∀ i, (F.module i).le (s.module i) (t.module i) = true) ∧
    F.objective.le s.objective t.objective = true

/-- All fields of a family are sound. -/
structure Family.Sound {K : Kernel} (F : Family K) : Prop where
  module : ∀ i, (F.module i).Sound
  objective : F.objective.Sound

/-- The embedding induced by a field-wise comparison. The kernel instance and
the schedule are unchanged; the data of each field is read with the more
general value. -/
def lift {K : Kernel} (F : Family K) (hF : F.Sound) {s t : Spec F} (h : s.le t) :
    Embedding (problem F s) (problem F t) where
  map x :=
    { base := x.base
      data := fun i => (F.module i).embed (h.1 i) x.base (x.data i)
      admitted := fun i => (hF.module i).admits _ _ (h.1 i) x.base (x.data i) (x.admitted i)
      objectiveData := F.objective.embed h.2 x.base x.objectiveData
      objectiveAdmitted :=
        hF.objective.admits _ _ h.2 x.base x.objectiveData x.objectiveAdmitted }
  forth _ σ := σ
  back _ σ := σ

end Lax434175.Assembly
end

-- Lax434175.Parameters
section
namespace Lax434175.Parameters
end Lax434175.Parameters
end

-- Lax434175.Online
section
namespace Lax434175.Online

open Lax434175.Problems

/-- How the instances of a problem are revealed over time. -/
structure Revelation (P : Problem) where
  /-- The two instances look the same to the scheduler at time `t`. -/
  same : P.Inst → P.Inst → NNRat → Prop
  /-- Two schedules of two instances made the same decisions up to time `t`. -/
  agree : (x y : P.Inst) → P.Sched x → P.Sched y → NNRat → Prop

variable {P : Problem}

end Lax434175.Online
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

-- Lax496464.WH_A1_FptTime
section
namespace Lax496464.WH_A1_FptTime

open Lax808846.Ram Lax759944.BinaryWordEncoding Lax759944.RamPolytime

/-- The fixed-parameter bound `f(k) · (n + 1)^d`, for a parameter value `k` and an input size `n`. -/
def fptBound (f : ℕ → ℕ) (d k n : ℕ) : ℕ := f k * (n + 1) ^ d

/-- On every word `x` of `D`, the program `p` computes `F x` from the tape `x.length :: x`
within `B = f(κ x) · (bitSize x + 1)^d` instructions, at every word length `w ≥ B`; and the
tape and the output fit in words of length `B`. -/
def ComputesInFptTime (p : Program) (D : Set (List ℕ)) (κ : List ℕ → ℕ)
    (F : List ℕ → List ℕ) (f : ℕ → ℕ) (d : ℕ) : Prop :=
  ∀ x ∈ D,
    FitsInWords (fptBound f d (κ x) (bitSize x)) ((x.length :: x) ++ F x) ∧
      ∀ w : ℕ, fptBound f d (κ x) (bitSize x) ≤ w →
        ∃ t ≤ fptBound f d (κ x) (bitSize x), RunsTo w p (x.length :: x) (F x) t

/-- **Fixed-parameter time.** `F` is computable on the words of `D` in time `f(κ x) · (|x| + 1)^d`
by one program, for a computable `f` and a constant `d`. -/
def FptTimeOn (D : Set (List ℕ)) (κ : List ℕ → ℕ) (F : List ℕ → List ℕ) : Prop :=
  ∃ (p : Program) (f : ℕ → ℕ) (d : ℕ), Computable f ∧ ComputesInFptTime p D κ F f d

/-- **Polynomial time.** `F` is computable on the words of `D` in time `c · (|x| + 1)^d` by one
program. -/
def PolyTimeOn (D : Set (List ℕ)) (F : List ℕ → List ℕ) : Prop :=
  ∃ (p : Program) (c d : ℕ), ComputesInFptTime p D (fun _ => 0) F (fun _ => c) d

end Lax496464.WH_A1_FptTime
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

-- Lax888481.ParameterizedComplexity
section
namespace Lax888481.ParameterizedComplexity

open Lax808846.Ram Lax808846.RamComputes

/-- A parameterized problem: the words that encode an instance, which of them are
yes-instances, and the parameter each one carries. -/
structure Problem where
  /-- The words that encode an instance. A program may do anything on the others. -/
  Domain : Set (List ℕ)
  /-- The yes-instances. -/
  Yes : List ℕ → Prop
  /-- The parameter, read off the word. -/
  param : List ℕ → ℕ

/-- The word `x` fits at word length `w`, with room for `c` times its length: every
entry `v` of `x` satisfies `c * (x.length + v + 1) ≤ 2 ^ w`. -/
def Fits (c w : ℕ) (x : List ℕ) : Prop := ∀ v ∈ x, c * (x.length + v + 1) ≤ 2 ^ w

/-- The map `f` is an fpt-reduction from `P` to `Q`, computed by `prog` within
`c * g k * (|x| + 1)` instructions and raising the parameter by at most `h`. -/
structure IsFptReduction (P Q : Problem) (f : List ℕ → List ℕ) (prog : Program)
    (c : ℕ) (g h : ℕ → ℕ) : Prop where
  /-- The image of an admissible word is admissible. -/
  maps_domain : ∀ x ∈ P.Domain, f x ∈ Q.Domain
  /-- Yes-instances go to yes-instances, and no-instances to no-instances. -/
  correct : ∀ x ∈ P.Domain, (P.Yes x ↔ Q.Yes (f x))
  /-- The new parameter is bounded by a function of the old one alone. -/
  param_le : ∀ x ∈ P.Domain, Q.param (f x) ≤ h (P.param x)
  /-- At every word length, the program computes `f` on every admissible word that fits
  and whose image fits, within the stated bound. -/
  time : ∀ w : ℕ, ComputesInTime w prog
    {x | x ∈ P.Domain ∧ Fits c w x ∧ Fits c w (f x)}
    f (fun x => c * g (P.param x) * (x.length + 1))

/-- `P` **fpt-reduces** to `Q`. -/
def FptReduces (P Q : Problem) : Prop :=
  ∃ (f : List ℕ → List ℕ) (prog : Program) (c : ℕ) (g h : ℕ → ℕ),
    IsFptReduction P Q f prog c g h

@[inherit_doc] infix:50 " ≤fpt " => FptReduces

end Lax888481.ParameterizedComplexity
end

-- Lax496464.WH_A2_FptReductions
section
namespace Lax496464.WH_A2_FptReductions

open Lax888481.ParameterizedComplexity (Problem)

open Lax496464.WH_A1_FptTime

/-- **Step 1 of a reduction: construction and correctness.** `R` maps instances of `P` to
instances of `Q`, yes-instances to yes-instances and no-instances to no-instances. -/
structure IsReduction (P Q : Problem) (R : List ℕ → List ℕ) : Prop where
  /-- Instances go to instances. -/
  maps_domain : ∀ x ∈ P.Domain, R x ∈ Q.Domain
  /-- Yes-instances go to yes-instances, and no-instances to no-instances. -/
  correct : ∀ x ∈ P.Domain, (P.Yes x ↔ Q.Yes (R x))

/-- **Step 2 of a reduction: the parameter bound.** The parameter of `R x` is at most a computable
function of the parameter of `x`. -/
def ParamBounded (P Q : Problem) (R : List ℕ → List ℕ) : Prop :=
  ∃ g : ℕ → ℕ, Computable g ∧ ∀ x ∈ P.Domain, Q.param (R x) ≤ g (P.param x)

/-- An **fpt-reduction** [FG06, Definition 2.1]: a reduction with a bounded parameter,
computable in fixed-parameter time (**step 3**) on the instances of `P`. -/
structure IsFptReduction (P Q : Problem) (R : List ℕ → List ℕ) : Prop where
  /-- Construction and correctness. -/
  reduction : IsReduction P Q R
  /-- The parameter bound. -/
  param_bounded : ParamBounded P Q R
  /-- The running time. -/
  fpt_time : FptTimeOn P.Domain P.param R

/-- `P` **fpt-reduces** to `Q`. -/
def FptReduces (P Q : Problem) : Prop := ∃ R, IsFptReduction P Q R

@[inherit_doc] scoped infix:50 " ≤ᶠᵖᵗ " => FptReduces

/-- `P` is a **parameterized problem**: its parameter is computable
in polynomial time on its instances [FG06, Definition 1.1]. -/
def IsParameterized (P : Problem) : Prop := PolyTimeOn P.Domain fun x => [P.param x]

/-- `[C]^fpt`: the parameterized problems that fpt-reduce to a member of `C`. -/
def Closure (C : Set Problem) : Set Problem :=
  {P | IsParameterized P ∧ ∃ Q ∈ C, P ≤ᶠᵖᵗ Q}

/-- `Q` is **`C`-hard**: every member of `C` fpt-reduces to it. -/
def Hard (C : Set Problem) (Q : Problem) : Prop := ∀ P ∈ C, P ≤ᶠᵖᵗ Q

end Lax496464.WH_A2_FptReductions
end

-- Lax434175.WordProblems
section
namespace Lax434175.WordProblems
end Lax434175.WordProblems
end

-- Lax496464.WH_B1_Structures
section
namespace Lax496464.WH_B1_Structures

open scoped BigOperators

/-- A finite relational structure. -/
structure Structure where
  /-- The vocabulary: the arities of the relation symbols `0, 1, …`. -/
  arities : List ℕ
  /-- The universe is `{0, …, size - 1}`. -/
  size : ℕ
  /-- The relation of each symbol, as a set of tuples. -/
  rel : ℕ → Finset (List ℕ)
  /-- Every arity is at least one. -/
  arity_pos : ∀ a ∈ arities, 1 ≤ a
  /-- The tuples of symbol `i` have its arity and entries in the universe; other symbols have no
  tuples. -/
  wf : ∀ i, ∀ t ∈ rel i, i < arities.length ∧ t.length = arities.getD i 0 ∧ ∀ a ∈ t, a < size

/-- The block of one relation: the number of its tuples, then the tuples, in some order without
repetition. -/
def EncodesRel (R : Finset (List ℕ)) (blk : List ℕ) : Prop :=
  ∃ ts : List (List ℕ), ts.Nodup ∧ ts.toFinset = R ∧ blk = ts.length :: ts.flatten

/-- The word `x` is an encoding of the structure `A`: the number of symbols, the arities, the size
of the universe, and one block per symbol. -/
def Encodes (x : List ℕ) (A : Structure) : Prop :=
  ∃ blocks : List (List ℕ), blocks.length = A.arities.length ∧
    (∀ i < A.arities.length, EncodesRel (A.rel i) (blocks.getD i [])) ∧
    x = A.arities.length :: (A.arities ++ A.size :: blocks.flatten)

end Lax496464.WH_B1_Structures
end

-- Lax496464.WH_B2_FirstOrder
section
namespace Lax496464.WH_B2_FirstOrder

open Lax496464.WH_B1_Structures

/-- First-order formulas, with atoms for the vocabulary's relation symbols and for one free relation
variable. -/
inductive Formula
  /-- The atom `R_i x_{a_1} … x_{a_r}`. -/
  | rel (i : ℕ) (xs : List ℕ)
  /-- The atom `X x_{a_1} … x_{a_s}` of the free relation variable. -/
  | setVar (xs : List ℕ)
  /-- The equation `x = y`. -/
  | eq (x y : ℕ)
  /-- Negation. -/
  | neg (φ : Formula)
  /-- Conjunction. -/
  | and (φ ψ : Formula)
  /-- Disjunction. -/
  | or (φ ψ : Formula)
  /-- Existential quantification. -/
  | ex (x : ℕ) (φ : Formula)
  /-- Universal quantification. -/
  | all (x : ℕ) (φ : Formula)

/-- An assignment of universe elements to variables. -/
abbrev Assignment := ℕ → ℕ

/-- The assignment `ρ` changed to send `x` to `a`. -/
def Assignment.update (ρ : Assignment) (x a : ℕ) : Assignment :=
  fun y => if y = x then a else ρ y

/-- **Satisfaction.** The formula holds in `A`, with the relation variable interpreted as `S`,
under the assignment `ρ`. -/
def Sat (A : Structure) (S : Set (List ℕ)) : Formula → Assignment → Prop
  | .rel i xs, ρ => xs.map ρ ∈ A.rel i
  | .setVar xs, ρ => xs.map ρ ∈ S
  | .eq x y, ρ => ρ x = ρ y
  | .neg φ, ρ => ¬ Sat A S φ ρ
  | .and φ ψ, ρ => Sat A S φ ρ ∧ Sat A S ψ ρ
  | .or φ ψ, ρ => Sat A S φ ρ ∨ Sat A S ψ ρ
  | .ex x φ, ρ => ∃ a, a < A.size ∧ Sat A S φ (ρ.update x a)
  | .all x φ, ρ => ∀ a, a < A.size → Sat A S φ (ρ.update x a)

/-- The free (individual) variables of a formula. -/
def Formula.freeVars : Formula → Finset ℕ
  | .rel _ xs => xs.toFinset
  | .setVar xs => xs.toFinset
  | .eq x y => {x, y}
  | .neg φ => φ.freeVars
  | .and φ ψ => φ.freeVars ∪ ψ.freeVars
  | .or φ ψ => φ.freeVars ∪ ψ.freeVars
  | .ex x φ => φ.freeVars.erase x
  | .all x φ => φ.freeVars.erase x

/-- The formula is a **sentence**: it has no free individual variables (the relation variable may
occur). -/
def IsSentence (φ : Formula) : Prop := φ.freeVars = ∅

/-- The formula fits the vocabulary `arities`, and uses the relation variable at arity `s`. -/
def Formula.Fits (arities : List ℕ) (s : ℕ) : Formula → Prop
  | .rel i xs => i < arities.length ∧ xs.length = arities.getD i 0
  | .setVar xs => xs.length = s
  | .eq _ _ => True
  | .neg φ => φ.Fits arities s
  | .and φ ψ => φ.Fits arities s ∧ ψ.Fits arities s
  | .or φ ψ => φ.Fits arities s ∧ ψ.Fits arities s
  | .ex _ φ => φ.Fits arities s
  | .all _ φ => φ.Fits arities s

/-- The formula is quantifier-free. -/
def Formula.IsQF : Formula → Prop
  | .ex _ _ => False
  | .all _ _ => False
  | .neg φ => φ.IsQF
  | .and φ ψ => φ.IsQF ∧ ψ.IsQF
  | .or φ ψ => φ.IsQF ∧ ψ.IsQF
  | _ => True

/-- A block of existential quantifiers over the variables `xs`. -/
def Formula.exBlock (xs : List ℕ) (φ : Formula) : Formula := xs.foldr Formula.ex φ

/-- A block of universal quantifiers over the variables `xs`. -/
def Formula.allBlock (xs : List ℕ) (φ : Formula) : Formula := xs.foldr Formula.all φ

/-- `Alt true t φ` is `φ ∈ Σ_t` and `Alt false t φ` is `φ ∈ Π_t`: `t` alternating blocks of
quantifiers, the first existential or universal respectively, in front of a quantifier-free
formula. -/
def Alt : Bool → ℕ → Formula → Prop
  | _, 0, φ => φ.IsQF
  | true, t + 1, φ => ∃ xs ψ, φ = Formula.exBlock xs ψ ∧ Alt false t ψ
  | false, t + 1, φ => ∃ xs ψ, φ = Formula.allBlock xs ψ ∧ Alt true t ψ

/-- `φ ∈ Π_t`. -/
abbrev IsPi (t : ℕ) (φ : Formula) : Prop := Alt false t φ

end Lax496464.WH_B2_FirstOrder
end

-- Lax496464.WH_B3_LogicProblems
section
namespace Lax496464.WH_B3_LogicProblems

open Lax496464.WH_B1_Structures Lax496464.WH_B2_FirstOrder

open Lax888481.ParameterizedComplexity (Problem)

/-- The word `x` is the word of the structure `A` followed by the number `k`. -/
def EncodesWD (x : List ℕ) (A : Structure) (k : ℕ) : Prop :=
  ∃ y, Encodes y A ∧ x = y ++ [k]

/-- A **witness** of weight `k` for `φ(X)` in `A`, with `X` of arity `s`: a set of `k` tuples of
length `s` over the universe that, taken as the value of `X`, makes `φ` true. -/
def Witness (A : Structure) (φ : Formula) (s k : ℕ) : Prop :=
  φ.Fits A.arities s ∧ ∃ S : Finset (List ℕ), S.card = k ∧
    (∀ t ∈ S, t.length = s ∧ ∀ a ∈ t, a < A.size) ∧ Sat A ↑S φ fun _ => 0

/-- **`p-WD_φ`**, weighted Fagin definability of `φ(X)` with `X` of arity `s`. -/
def pWD (φ : Formula) (s : ℕ) : Problem where
  Domain := {x | ∃ A k, EncodesWD x A k}
  Yes x := ∃ A k, EncodesWD x A k ∧ Witness A φ s k
  param x := x.getLast?.getD 0

end Lax496464.WH_B3_LogicProblems
end

-- Lax496464.WH_B4_Hierarchies
section
namespace Lax496464.WH_B4_Hierarchies

open Lax496464.WH_B2_FirstOrder Lax496464.WH_B3_LogicProblems Lax496464.WH_A2_FptReductions

open Lax888481.ParameterizedComplexity (Problem)

/-- **`p-WD-Π_t`**: the weighted definability problems of `Π_t`-sentences. -/
def pWDPi (t : ℕ) : Set Problem :=
  {P | ∃ (φ : Formula) (s : ℕ), IsPi t φ ∧ IsSentence φ ∧ P = pWD φ s}

/-- **`W[t]`**, the `t`-th class of the W-hierarchy. -/
def W (t : ℕ) : Set Problem := Closure (pWDPi t)

end Lax496464.WH_B4_Hierarchies
end

-- Lax434175.Results
section
namespace Lax434175.Results

open Lax434175.Problems Lax434175.Kernels Lax434175.Assembly Lax434175.Parameters

open Lax434175.WordProblems Lax434175.Online

open Lax808846.Ram Lax759944.BinaryWordEncoding

open Lax496464.WH_A1_FptTime Lax496464.WH_A2_FptReductions Lax496464.WH_B4_Hierarchies

/-- Parameterized problems on words. -/
abbrev WP := Lax888481.ParameterizedComplexity.Problem

/-- A reading of a problem: words of instances, schedules from words, and what
an online scheduler sees. -/
structure PReading (P : Problem) where
  /-- The word encodes the instance. -/
  Encodes : List ℕ → P.Inst → Prop
  /-- The word writes the schedule of the instance. -/
  Decodes : (x : P.Inst) → List ℕ → P.Sched x → Prop
  /-- What is revealed over time. -/
  reveal : Revelation P

/-- A reading of a family. -/
structure Reading {K : Kernel} (F : Family K) where
  /-- The word encodes the instance. -/
  Encodes : (s : Spec F) → List ℕ → Inst F s → Prop
  /-- The word writes the schedule of the instance. -/
  Decodes : (s : Spec F) → (x : Inst F s) → List ℕ → (problem F s).Sched x → Prop
  /-- What is revealed over time. -/
  reveal : (s : Spec F) → Revelation (problem F s)

/-- The reading of the problem of one specification. -/
def Reading.at {K : Kernel} {F : Family K} (R : Reading F) (s : Spec F) :
    PReading (problem F s) :=
  ⟨R.Encodes s, R.Decodes s, R.reveal s⟩

/-- A parameter of the decision version: a function of the instance and the
threshold. -/
abbrev TParameter (P : Problem) := P.Inst → ℤ → ℕ

variable {P : Problem} (R : PReading P)

/-- The word presents the instance with the threshold. -/
def EncodesDecision (w : List ℕ) (x : P.Inst) (D : ℤ) : Prop :=
  ∃ y, w = y ++ [if D < 0 then 1 else 0, D.natAbs] ∧ R.Encodes y x

open Classical in
/-- The decision version with a parameter, as a parameterized problem on words. -/
noncomputable def parameterized (κ : TParameter P) : WP where
  Domain := {w | ∃ x D, EncodesDecision R w x D}
  Yes w := ∃ x D, EncodesDecision R w x D ∧ P.Decides x D
  param w := if h : ∃ x D, EncodesDecision R w x D then κ h.choose h.choose_spec.choose else 0

/-- W[t]-hard. -/
def WHard (t : ℕ) (κ : TParameter P) : Prop := Hard (W t) (parameterized R κ)

end Lax434175.Results
end

-- Lax434175.Propagation
section
namespace Lax434175.Propagation

open Lax434175 Lax434175.Problems Lax434175.Kernels Lax434175.Assembly Lax434175.Results

variable {K : Kernel} {F : Family K} (hF : F.Sound) (R : Reading F)

/-- The reading lifts along `s ≤ t`. -/
def Lifts {s t : Spec F} (h : s.le t) : Prop :=
  (∀ x w, R.Encodes s w x → R.Encodes t w ((lift F hF h).map x)) ∧
    ∀ x w σ, R.Decodes t ((lift F hF h).map x) w σ → R.Decodes s x w σ

variable {hF R}

/-- The reading determines the answer for `t`. -/
def Determined (R : Reading F) (t : Spec F) : Prop :=
  ∀ u y y' D D', EncodesDecision (R.at t) u y D → EncodesDecision (R.at t) u y' D' →
    D = D' ∧ ((problem F t).Decides y D ↔ (problem F t).Decides y' D')

open Lax496464.WH_A2_FptReductions Lax496464.WH_B4_Hierarchies

variable {s t : Spec F} {h : s.le t}

axiom wHard_up (hl : Lifts hF R h) (hd : Determined R t) (w : ℕ)
    {κs : TParameter (problem F s)} {κt : TParameter (problem F t)} (g : ℕ → ℕ)
    (hg : Computable g) (hκ : ∀ u x D y D', EncodesDecision (R.at s) u x D → EncodesDecision (R.at t) u y D' →
      κt y D' ≤ g (κs x D)) :
    WHard (R.at s) w κs → WHard (R.at t) w κt

end Lax434175.Propagation
end

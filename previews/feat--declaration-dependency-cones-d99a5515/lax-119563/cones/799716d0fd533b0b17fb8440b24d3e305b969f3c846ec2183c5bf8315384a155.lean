-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Bits
import Mathlib.SetTheory.Cardinal.Finite

-- Lax119563.ColoredGraphs
section
namespace Lax119563
end Lax119563

namespace Lax119563.ColoredGraphs
end Lax119563.ColoredGraphs

namespace Lax119563.ColoredGraphs.ColoredGraph
end Lax119563.ColoredGraphs.ColoredGraph
end

-- Lax119563.BinaryEncodings
section
open Lax119563.ColoredGraphs

namespace Lax119563.BinaryEncodings

/-- The self-delimiting binary code of a natural number: its binary digits `d`, least
significant first, each written as `true, d`, followed by `false`. -/
def encodeNat (m : ℕ) : List Bool :=
  (Nat.bits m).flatMap (fun d => [true, d]) ++ [false]

end Lax119563.BinaryEncodings
end

-- Lax489179.Algorithms
section
namespace Lax489179
end Lax489179

namespace Lax489179.Algorithms
end Lax489179.Algorithms

namespace Lax489179.Algorithms.Mode
end Lax489179.Algorithms.Mode

namespace Lax489179.Algorithms.Mode.deterministic
end Lax489179.Algorithms.Mode.deterministic

namespace Lax489179.Algorithms.Mode.randomized
end Lax489179.Algorithms.Mode.randomized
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

end Lax489179.TuringMachine
end

-- Lax119563.DeterministicTime
section
open Lax489179.TuringMachine

namespace Lax119563.DeterministicTime

/-- The configuration of `M` after `t` steps on input `x`. -/
def runOn (M : Machine) (x : List Bool) (t : ℕ) : Config M :=
  run M t (fun _ => false) (init M x)

/-- `M` halts on input `x` within `t` steps: its answer is present after `t` steps. -/
def HaltsWithin (M : Machine) (x : List Bool) (t : ℕ) : Prop :=
  (runOn M x t).answer.isSome

/-- `M` decides `P` on input `x` within `t` steps: it halts within `t` steps and returns
`true` exactly when `P` holds. -/
def DecidesExactlyWithin (M : Machine) (x : List Bool) (P : Prop) (t : ℕ) : Prop :=
  ∃ b, (runOn M x t).answer = some b ∧ (b = true ↔ P)

/-- `M` computes `y` from `x` within `t` steps: it halts within `t` steps, and then tape `0`
holds `y` in the layout of an input. -/
def ComputesWithin (M : Machine) (x y : List Bool) (t : ℕ) : Prop :=
  HaltsWithin M x t ∧ (runOn M x t).tape 0 = (init M y).tape 0

end Lax119563.DeterministicTime
end

-- Lax119563.ParameterizedComplexity
section
namespace Lax119563.ParameterizedComplexity.IsFptReduction
end Lax119563.ParameterizedComplexity.IsFptReduction

open Lax119563.BinaryEncodings Lax119563.DeterministicTime

open Lax489179.TuringMachine (Machine Deterministic)

namespace Lax119563.ParameterizedComplexity

/-- A parameterized problem: a language of bit strings with a parameterization. -/
structure ParameterizedProblem where
  /-- The language. -/
  L : Set (List Bool)
  /-- The parameterization. -/
  κ : List Bool → ℕ

/-- `f` is computable: a deterministic multitape machine computes `f k` from `k`. -/
def MachineComputable (f : ℕ → ℕ) : Prop :=
  ∃ M : Machine, Deterministic M ∧ ∀ k : ℕ, ∃ t : ℕ, ComputesWithin M (encodeNat k) (encodeNat (f k)) t

/-- The parameterization of `P` is computable in polynomial time. -/
def IsParameterized (P : ParameterizedProblem) : Prop :=
  ∃ M : Machine, Deterministic M ∧ ∃ C d : ℕ,
    ∀ x : List Bool, ComputesWithin M x (encodeNat (P.κ x)) (C * (x.length + 1) ^ d)

/-- **XP**: the parameterized problems decided in time `f(κ x) · (|x| + 1)^{f(κ x)}` for a
computable `f`. -/
def XP : Set ParameterizedProblem :=
  {P | IsParameterized P ∧ ∃ M : Machine, Deterministic M ∧ ∃ f : ℕ → ℕ, MachineComputable f ∧
    ∀ x : List Bool, DecidesExactlyWithin M x (x ∈ P.L) (f (P.κ x) * (x.length + 1) ^ f (P.κ x))}

end Lax119563.ParameterizedComplexity
end

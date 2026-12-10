-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.SetTheory.Cardinal.Finite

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

/-- `M` decides `P` on input `x` within `t` steps: it halts within `t` steps and returns
`true` exactly when `P` holds. -/
def DecidesExactlyWithin (M : Machine) (x : List Bool) (P : Prop) (t : ℕ) : Prop :=
  ∃ b, (runOn M x t).answer = some b ∧ (b = true ↔ P)

/-- The language `L` is decidable in time `O(f(n))` by a deterministic multitape Turing
machine. -/
def DecidableInTime (L : Set (List Bool)) (f : ℕ → ℝ) : Prop :=
  ∃ M : Machine, Deterministic M ∧ ∃ C : ℕ,
    ∀ x : List Bool, DecidesExactlyWithin M x (x ∈ L) ⌊C * f x.length + C⌋₊

end Lax119563.DeterministicTime
end

-- Lax119563.ExponentialTimeHierarchy
section
open Lax119563.DeterministicTime

namespace Lax119563.ExponentialTimeHierarchy

/-- **The deterministic time hierarchy theorem** for the bounds `2^n` and `2^{n/4}`. -/
axiom exp_time_hierarchy :
    ∃ L : Set (List Bool),
      DecidableInTime L (fun n => (2 : ℝ) ^ (n : ℝ)) ∧
        ¬ DecidableInTime L (fun n => (2 : ℝ) ^ ((n : ℝ) / 4))

end Lax119563.ExponentialTimeHierarchy
end

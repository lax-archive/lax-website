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

-- Lax119563.BinaryEncodings
section
namespace Lax119563.BinaryEncodings
end Lax119563.BinaryEncodings
end

-- Lax489179.TuringMachine
section
namespace Lax489179.TuringMachine

inductive Move
  | left
  | stay
  | right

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

def Deterministic (M : Machine) : Prop :=
  ∀ q scanned, M.transition q scanned false = M.transition q scanned true

end Lax489179.TuringMachine
end

-- Lax119563.DeterministicTime
section
namespace Lax119563.DeterministicTime
end Lax119563.DeterministicTime
end

-- Lax119563.ParameterizedComplexity
section
open Lax119563.BinaryEncodings Lax119563.DeterministicTime

open Lax489179.TuringMachine (Machine Deterministic)

namespace Lax119563.ParameterizedComplexity

/-- A parameterized problem: a language of bit strings with a parameterization. -/
structure ParameterizedProblem where
  /-- The language. -/
  L : Set (List Bool)
  /-- The parameterization. -/
  κ : List Bool → ℕ

end Lax119563.ParameterizedComplexity
end

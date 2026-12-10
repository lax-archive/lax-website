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
namespace Lax119563.BinaryEncodings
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
namespace Lax489179.TuringMachine.Config
end Lax489179.TuringMachine.Config

namespace Lax489179.TuringMachine.init
end Lax489179.TuringMachine.init

namespace Lax489179.TuringMachine.run
end Lax489179.TuringMachine.run

namespace Lax489179.TuringMachine.step
end Lax489179.TuringMachine.step

namespace Lax489179.TuringMachine.Move.offset
end Lax489179.TuringMachine.Move.offset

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
namespace Lax119563
end Lax119563

namespace Lax119563.DeterministicTime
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

end Lax119563.ParameterizedComplexity
end

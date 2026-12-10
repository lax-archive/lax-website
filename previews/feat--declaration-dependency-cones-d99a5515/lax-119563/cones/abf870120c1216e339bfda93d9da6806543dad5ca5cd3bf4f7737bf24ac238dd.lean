-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Computability.TuringMachine.PostTuringMachine
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Multiset.Basic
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
namespace Lax489179.TuringMachine
end Lax489179.TuringMachine

namespace Lax489179.TuringMachine.Config
end Lax489179.TuringMachine.Config

namespace Lax489179.TuringMachine.Instruction
end Lax489179.TuringMachine.Instruction

namespace Lax489179.TuringMachine.Machine
end Lax489179.TuringMachine.Machine

namespace Lax489179.TuringMachine.Move
end Lax489179.TuringMachine.Move

namespace Lax489179.TuringMachine.init
end Lax489179.TuringMachine.init

namespace Lax489179.TuringMachine.run
end Lax489179.TuringMachine.run

namespace Lax489179.TuringMachine.step
end Lax489179.TuringMachine.step

namespace Lax489179.TuringMachine.Instruction.halt
end Lax489179.TuringMachine.Instruction.halt

namespace Lax489179.TuringMachine.Instruction.next
end Lax489179.TuringMachine.Instruction.next

namespace Lax489179.TuringMachine.Move.left
end Lax489179.TuringMachine.Move.left

namespace Lax489179.TuringMachine.Move.offset
end Lax489179.TuringMachine.Move.offset

namespace Lax489179.TuringMachine.Move.right
end Lax489179.TuringMachine.Move.right

namespace Lax489179.TuringMachine.Move.stay
end Lax489179.TuringMachine.Move.stay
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
namespace Lax119563.ParameterizedComplexity
end Lax119563.ParameterizedComplexity

namespace Lax119563.ParameterizedComplexity.IsFptReduction
end Lax119563.ParameterizedComplexity.IsFptReduction

namespace Lax119563.ParameterizedComplexity.ParameterizedProblem
end Lax119563.ParameterizedComplexity.ParameterizedProblem
end

-- Lax119563.WeisfeilerLeman
section
namespace Lax119563.WeisfeilerLeman
end Lax119563.WeisfeilerLeman

namespace Lax119563.WeisfeilerLeman.AtomicType
end Lax119563.WeisfeilerLeman.AtomicType

namespace Lax119563.WeisfeilerLeman.Color
end Lax119563.WeisfeilerLeman.Color

namespace Lax119563.WeisfeilerLeman.color
end Lax119563.WeisfeilerLeman.color
end

-- Lax434930.PolynomialTime
section
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.MachineModels
section
namespace Lax434930.MachineModels

open Turing PolynomialTime

/-- A finite elementary single-tape machine, with ordinary binary input. -/
structure SingleTape where
  Γ : Type
  Q : Type
  [alphabet : Fintype Γ]
  [control : Fintype Q]
  [blank : Inhabited Γ]
  [initial : Inhabited Q]
  input : Bool ↪ Γ
  input_ne_blank : ∀ b, input b ≠ default
  transition : TM0.Machine Γ Q
  accept : Q → Bool

attribute [instance] SingleTape.alphabet SingleTape.control SingleTape.blank SingleTape.initial

end Lax434930.MachineModels
end

-- Lax434930.ExponentialTime
section
namespace Lax434930.ExponentialTime
end Lax434930.ExponentialTime
end

-- Lax119563.WLProblems
section
open Lax119563.ColoredGraphs Lax119563.WeisfeilerLeman Lax119563.BinaryEncodings

open Lax119563.ParameterizedComplexity

namespace Lax119563.WLProblems

/-- The number whose code `encodeNat` begins a bit string. -/
def leadingNat : List Bool → ℕ
  | true :: d :: rest => (if d then 1 else 0) + 2 * leadingNat rest
  | _ => 0

end Lax119563.WLProblems
end

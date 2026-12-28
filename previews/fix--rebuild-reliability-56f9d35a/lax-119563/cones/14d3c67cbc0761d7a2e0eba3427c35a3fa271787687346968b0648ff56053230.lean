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
namespace Lax119563.ColoredGraphs
end Lax119563.ColoredGraphs
end

-- Lax119563.BinaryEncodings
section
namespace Lax119563.BinaryEncodings
end Lax119563.BinaryEncodings
end

-- Lax119563.ParameterizedComplexity
section
namespace Lax119563.ParameterizedComplexity
end Lax119563.ParameterizedComplexity
end

-- Lax119563.WeisfeilerLeman
section
namespace Lax119563.WeisfeilerLeman
end Lax119563.WeisfeilerLeman
end

-- Lax434930.PolynomialTime
section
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

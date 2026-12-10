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

/-- A *colored graph* on the vertex set `{0, …, n-1}`, with colors in `ℕ`. -/
structure ColoredGraph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The underlying simple graph; `graph.Adj p q` means that `pq` is an edge. -/
  graph : SimpleGraph (Fin n)
  /-- The vertex coloring. -/
  color : Fin n → ℕ

end Lax119563.ColoredGraphs
end

-- Lax119563.BinaryEncodings
section
open Lax119563.ColoredGraphs

namespace Lax119563.BinaryEncodings

/-- The self-delimiting binary code of a natural number: its binary digits `d`, least
significant first, each written as `true, d`, followed by `false`. -/
def encodeNat (m : ℕ) : List Bool :=
  (Nat.bits m).flatMap (fun d => [true, d]) ++ [false]

/-- The code of a list of natural numbers: the concatenation of the codes of its entries. -/
def encodeNats (l : List ℕ) : List Bool :=
  l.flatMap encodeNat

open Classical in
/-- The edges `(u, v)` with `u < v` of a colored graph, in lexicographic order. -/
noncomputable def edgeList (G : ColoredGraph) : List (ℕ × ℕ) :=
  (List.finRange G.n).flatMap fun u =>
    ((List.finRange G.n).filter fun v => u < v ∧ G.graph.Adj u v).map fun v => ((u : ℕ), (v : ℕ))

/-- The description `n, χ(0), …, χ(n-1), m, u₁, v₁, …, u_m, v_m` of a colored graph. -/
noncomputable def graphDescription (G : ColoredGraph) : List ℕ :=
  G.n :: (List.finRange G.n).map G.color ++
    (edgeList G).length :: (edgeList G).flatMap fun e => [e.1, e.2]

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
namespace Lax119563.WLProblems.leadingNat
end Lax119563.WLProblems.leadingNat

open Lax119563.ColoredGraphs Lax119563.WeisfeilerLeman Lax119563.BinaryEncodings

open Lax119563.ParameterizedComplexity

namespace Lax119563.WLProblems

/-- The instance `k, description of G, description of H` as a list of natural numbers. -/
noncomputable def wlWord (k : ℕ) (G H : ColoredGraph) : List ℕ :=
  k :: (graphDescription G ++ graphDescription H)

/-- The binary encoding of the instance `(k, G, H)`: the code of `k` followed by the binary
encoding of the pair `(G, H)`. -/
noncomputable def encodeWLInstance (k : ℕ) (G H : ColoredGraph) : List Bool :=
  encodeNats (wlWord k G H)

end Lax119563.WLProblems
end

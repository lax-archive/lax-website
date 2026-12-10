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
open Lax119563.ColoredGraphs

namespace Lax119563.WeisfeilerLeman

/-- The atomic type of a `k`-tuple: which entries are equal, which entries are adjacent,
and the colors of the entries. -/
structure AtomicType (k : ℕ) where
  eq : Fin k → Fin k → Bool
  adj : Fin k → Fin k → Bool
  color : Fin k → ℕ

open Classical in
/-- The atomic type `atp_G(p̄)` of a tuple of vertices. -/
noncomputable def atp (G : ColoredGraph) {k : ℕ} (p : Fin k → Fin G.n) : AtomicType k :=
    { eq := fun i j => decide (p i = p j)
      adj := fun i j => decide (G.graph.Adj (p i) (p j))
      color := fun i => G.color (p i) }

/-- The colors used by `k`-WL in round `r`. -/
def Color (k : ℕ) : ℕ → Type
  | 0 => AtomicType k
  | r + 1 => Color k r × Multiset (Fin k → Color k r)

/-- The coloring `χ^{(r)}_k[G]` of `k`-tuples computed by `k`-WL in round `r`.
The tuple `Function.update p i q` is `p̄[q/i]`. -/
noncomputable def color (G : ColoredGraph) {k : ℕ} : (r : ℕ) → (Fin k → Fin G.n) → Color k r
  | 0, p => atp G p
  | r + 1, p =>
      (color G r p,
        (Finset.univ : Finset (Fin G.n)).val.map fun q i => color G r (Function.update p i q))

/-- `k`-WL distinguishes `G` and `H` after `r` rounds: some color of round `r` occurs a
different number of times among the `k`-tuples of `G` and of `H`. -/
def DistinguishesAfter (k r : ℕ) (G H : ColoredGraph) : Prop :=
  ∃ c : Color k r,
    Nat.card {p : Fin k → Fin G.n // color G r p = c} ≠
      Nat.card {q : Fin k → Fin H.n // color H r q = c}

/-- `k`-WL distinguishes `G` and `H`. -/
def Distinguishes (k : ℕ) (G H : ColoredGraph) : Prop :=
  ∃ r, DistinguishesAfter k r G H

end Lax119563.WeisfeilerLeman
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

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

open PolynomialTime Lax434930.MachineModels Turing

/-- Deterministic time bounded by two to a polynomial in the input length. -/
def EXPTIME : Set Language :=
  {A | ∃ (M : SingleTape) (p : Polynomial ℕ), ∀ w : Word,
    ∃ c : TM0.Cfg M.Γ M.Q,
      Nonempty (StateTransition.EvalsToInTime (TM0.step M.transition)
        (TM0.init (w.map M.input)) (some c) (2 ^ p.eval w.length)) ∧
      TM0.step M.transition c = none ∧ (M.accept c.q = true ↔ w ∈ A)}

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

/-- **WL Distinguishing** as a language: the encodings of instances `(k, G, H)` such that
`k`-WL distinguishes `G` and `H`. -/
def WLDistinguishing : Set (List Bool) :=
  {w | ∃ (k : ℕ) (G H : ColoredGraph), w = encodeWLInstance k G H ∧ Distinguishes k G H}

end Lax119563.WLProblems
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates

namespace Lax434930.Certificates.pair
end Lax434930.Certificates.pair

namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax429075.Reductions
section
namespace Lax429075.Reductions

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

def ManyOne (A B : Language) : Prop :=
  ∃ f : Word → Word, Nonempty (Turing.TM2ComputableInPolyTime id id f) ∧
    ∀ x, x ∈ A ↔ f x ∈ B

end Lax429075.Reductions
end

-- Lax119563.EXPTIMEHardness
section
open Lax434930.ExponentialTime Lax429075.Reductions

open Lax119563.WLProblems

namespace Lax119563.EXPTIMEHardness

/-- **EXPTIME-hardness.** Every language in EXPTIME reduces in polynomial time to WL
Distinguishing. -/
axiom wl_exptime_hard : ∀ L ∈ EXPTIME, ManyOne L WLDistinguishing

end Lax119563.EXPTIMEHardness
end

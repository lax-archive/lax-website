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

/-- `R` is an **fpt-reduction** from `P` to `Q`. -/
structure IsFptReduction (P Q : ParameterizedProblem) (R : List Bool → List Bool) : Prop where
  /-- Yes-instances go to yes-instances, and no-instances to no-instances. -/
  correct : ∀ x : List Bool, x ∈ P.L ↔ R x ∈ Q.L
  /-- `R` is computable in fpt-time. -/
  fpt_time : ∃ M : Machine, Deterministic M ∧ ∃ f : ℕ → ℕ, MachineComputable f ∧ ∃ d : ℕ,
    ∀ x : List Bool, ComputesWithin M x (R x) (f (P.κ x) * (x.length + 1) ^ d)
  /-- The new parameter is bounded by a computable function of the old one. -/
  param_bounded : ∃ g : ℕ → ℕ, MachineComputable g ∧ ∀ x : List Bool, Q.κ (R x) ≤ g (P.κ x)

/-- `P` fpt-reduces to `Q`. -/
def FptReduces (P Q : ParameterizedProblem) : Prop := ∃ R, IsFptReduction P Q R

end Lax119563.ParameterizedComplexity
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

/-- The number whose code `encodeNat` begins a bit string. -/
def leadingNat : List Bool → ℕ
  | true :: d :: rest => (if d then 1 else 0) + 2 * leadingNat rest
  | _ => 0

/-- **WL Distinguishing** as a parameterized problem, with parameter `k`. -/
def paramWLProblem : ParameterizedProblem where
  L := WLDistinguishing
  κ := leadingNat

end Lax119563.WLProblems
end

-- Lax119563.XPHardness
section
open Lax119563.WLProblems Lax119563.ParameterizedComplexity

namespace Lax119563.XPHardness

/-- **XP-hardness.** Every problem in XP fpt-reduces to WL Distinguishing parameterized by the
dimension. -/
axiom wl_xp_hard : ∀ P ∈ XP, FptReduces P paramWLProblem

end Lax119563.XPHardness
end

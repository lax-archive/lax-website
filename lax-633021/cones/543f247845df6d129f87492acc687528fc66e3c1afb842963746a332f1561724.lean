-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.NthRootLemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.GetD
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation

/-- The coordinate sets of the level-`r` relaxation. -/
abbrev Coordinate (n r : ℕ) := {A : Finset (Fin n) // A.card ≤ r + 2}

/-- A vector with precisely the coordinates used by the relaxation. -/
abbrev MomentVector (n r : ℕ) := Coordinate n r → ℝ

/-- Read a coordinate, returning zero outside the truncated coordinate domain. -/
def value {n r : ℕ} (y : MomentVector n r) (A : Finset (Fin n)) : ℝ :=
  if h : A.card ≤ r + 2 then y ⟨A, h⟩ else 0

/-- The indicator encoding of a vertex set. -/
def indicator {n : ℕ} (r : ℕ) (I : Finset (Fin n)) : MomentVector n r :=
  fun A => if A.val ⊆ I then 1 else 0

end Lax633021.LinearRelaxation
end

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

def child (i : Fin m) (a : Q) (S : SetOfVertices n) : Prop :=
  S ⊆ B.part i ∧ ∀ f ∈ B.tests, ∀ c, f (a + c) → f (B.state i S + c)

def compatible (a : Fin m → Q) : Prop :=
  (∀ i, a i ∈ B.refs) ∧ B.accepts (∑ i, a i)

end Lax633021.ComponentTable
end

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth

/-- A tree decomposition of a simple graph: a finite tree of nodes with a bag
of graph vertices at each node, such that the bags cover every vertex and
every edge, and the nodes whose bags contain any fixed vertex induce a
connected subgraph of the tree. -/
structure TreeDecomposition {V : Type} (G : SimpleGraph V) where
  /-- The node type of the decomposition tree. -/
  Node : Type
  /-- The decomposition tree is finite. -/
  [nodeFintype : Fintype Node]
  /-- The graph on the decomposition nodes. -/
  tree : SimpleGraph Node
  /-- The node graph is a tree. -/
  isTree : tree.IsTree
  /-- The bag assigned to each decomposition node. -/
  bag : Node → Finset V
  /-- Every graph vertex appears in at least one bag. -/
  vertex_mem_bag : ∀ v : V, ∃ i : Node, v ∈ bag i
  /-- Every graph edge has both endpoints together in at least one bag. -/
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v → ∃ i : Node, u ∈ bag i ∧ v ∈ bag i
  /-- For each graph vertex, the nodes whose bags contain it induce a
  connected subgraph of the tree. -/
  bag_indices_connected :
    ∀ v : V, (tree.induce {i : Node | v ∈ bag i}).Connected

/-- `G` has a tree decomposition all of whose bags have at most `w + 1`
vertices. -/
def HasTreewidthAtMost {V : Type} (G : SimpleGraph V) (w : ℕ) : Prop :=
  ∃ D : TreeDecomposition G, ∀ i, (D.bag i).card ≤ w + 1

end Lax228581.Treewidth
end

-- Lax633021.CMSO
section
namespace Lax633021.CMSO

/-- The indices count the individual and set variables in scope. -/
inductive Formula : ℕ → ℕ → Type
  | equal {n k} (x y : Fin n) : Formula n k
  | vertex {n k} (x : Fin n) : Formula n k
  | incident {n k} (x e : Fin n) : Formula n k
  | mem {n k} (x : Fin n) (X : Fin k) : Formula n k
  | count {n k} (X : Fin k) (m : ℕ) (i : Fin (m + 1)) : Formula n k
  | neg {n k} (φ : Formula n k) : Formula n k
  | conj {n k} (φ ψ : Formula n k) : Formula n k
  | ex {n k} (φ : Formula (n + 1) k) : Formula n k
  | exSet {n k} (φ : Formula n (k + 1)) : Formula n k

abbrev Sentence := Formula 0 0

variable {V : Type} (G : SimpleGraph V)

abbrev Element := V ⊕ ↥G.edgeSet

def incidence : Element G → Element G → Prop
  | .inl v, .inr e => v ∈ e.val
  | _, _ => False

/-- A quantifier binds variable 0. A counting atom stores the modulus minus 1. -/
def eval {n k : ℕ} (φ : Formula n k) (x : Fin n → Element G)
    (X : Fin k → Set (Element G)) : Prop :=
  match φ with
  | .equal i j => x i = x j
  | .vertex i => ∃ v : V, x i = Sum.inl v
  | .incident i j => incidence G (x i) (x j)
  | .mem i j => x i ∈ X j
  | .count j m i => (X j).ncard % (m + 1) = i.val
  | .neg ψ => ¬ eval ψ x X
  | .conj ψ χ => eval ψ x X ∧ eval χ x X
  | .ex ψ => ∃ v, eval ψ (Fin.cons v x) X
  | .exSet ψ => ∃ S, eval ψ x (Fin.cons S X)

def Models (φ : Sentence) : Prop := eval G φ Fin.elim0 Fin.elim0

/-- Closure is required of the sentence itself, before the treewidth test. -/
def AdditiveHereditary (φ : Sentence) : Prop :=
  (∀ {U V : Type} [Finite U] [Finite V] (H : SimpleGraph U) (G : SimpleGraph V),
    Nonempty (H ↪g G) → Models G φ → Models H φ) ∧
  (∀ {U V : Type} [Finite U] [Finite V] (G : SimpleGraph U) (H : SimpleGraph V),
    Models G φ → Models H φ → Models (G ⊕g H) φ)

end Lax633021.CMSO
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

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses

/-- A class of finite simple graphs, represented on numbered vertex sets. -/
abbrev GraphClass := (n : ℕ) → Set (SimpleGraph (Fin n))

/-- Every graph that embeds as an induced subgraph of a member also belongs. -/
def IsHereditary (C : GraphClass) : Prop :=
  ∀ (m n : ℕ) (H : SimpleGraph (Fin m)) (G : SimpleGraph (Fin n)),
    G ∈ C n → Nonempty (H ↪g G) → H ∈ C m

end Lax633021.GraphClasses
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

/-- An independent set that achieves the requested multiplicative guarantee. -/
def IsApproximation {n : ℕ} (G : SimpleGraph (Fin n)) (w : Fin n → ℚ)
    (ε : ℚ) (I : Finset (Fin n)) : Prop :=
  G.IsIndepSet (I : Set (Fin n)) ∧
    ∀ J : Finset (Fin n), G.IsIndepSet (J : Set (Fin n)) →
      (1 - ε) * weight w J ≤ weight w I

end Lax633021.WeightedIndependentSet
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph
end Lax633021.InducedSubgraph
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

/-- Polynomial-time computation by one uniform word-RAM program, measured
in the bit-size of the logical word-list input. The physical input is explicitly
length-prefixed. All instructions of Lax808846 are available, including access
to the immutable original input independently of sequential reads. -/
def RamPolytime (f : List ℕ → List ℕ) : Prop :=
  ∃ (p : Program) (wordBound timeBound : Polynomial ℕ),
    ∀ x : List ℕ,
      FitsInWords (wordBound.eval (bitSize x)) ((x.length :: x) ++ f x) ∧
        ∀ w : ℕ, wordBound.eval (bitSize x) ≤ w →
          ∃ t ≤ timeBound.eval (bitSize x),
            RunsTo w p (x.length :: x) (f x) t

end Lax759944.RamPolytime
end

-- Lax633021.EdgeSublinearSeparators
section
namespace Lax633021.EdgeSublinearSeparators

open GraphClasses

/-- Each component after deleting `S` contains at most two thirds of the vertices. -/
def IsBalancedSeparator {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) : Prop :=
  ∀ K : (G.induce (↑S : Set (Fin n))ᶜ).ConnectedComponent,
    3 * K.supp.ncard ≤ 2 * n

end Lax633021.EdgeSublinearSeparators
end

-- Lax633021.RecursionDepth
section
namespace Lax633021.RecursionDepth

open WeightedIndependentSet (IsApproximation)

/-- Number of balanced reductions needed to reach order at most one. -/
def depth (n : ℕ) : ℕ :=
  if n ≤ 1 then 0 else 1 + depth (2 * n / 3)
termination_by n
decreasing_by omega

end Lax633021.RecursionDepth
end

-- Lax633021.Entropy
section
namespace Lax633021.Entropy

/-- Entropy measured with natural logarithms. -/
noncomputable def naturalEntropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  ∑ v, Real.negMulLog (π v)

/-- Shannon entropy in bits. -/
noncomputable def entropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  naturalEntropy π / Real.log 2

/-- Total product probability of ordered adjacent vertex pairs. -/
noncomputable def adjacencyMass {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (π : Fin n → ℝ) : ℝ :=
  ∑ u, ∑ v, if G.Adj u v then π u * π v else 0

/-- Sum of endpoint-cost products over unordered edges. -/
noncomputable def edgeCost {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (x : Fin n → ℝ) : ℝ :=
  adjacencyMass G x / 2

end Lax633021.Entropy
end

-- Lax633021.WeightedCuts
section
namespace Lax633021.WeightedCuts

open ComponentTable Lax633021.LinearRelaxation

variable {n : ℕ}

noncomputable def hull (w : Fin n → ℕ) (ok : SetOfVertices n → Prop) (k l : ℕ) :=
  convexHull ℝ {z | ∃ J, ok J ∧ mass w J = k ∧ z = indicator l J}

noncomputable def score (w : Fin n → ℕ) (W A : SetOfVertices n)
    {l : ℕ} (z : MomentVector n l) :=
  ∑ v ∈ W, (w v : ℝ) * value z (insert v A)

end Lax633021.WeightedCuts
end

-- Lax633021.HeavyVertices
section
namespace Lax633021.HeavyVertices

open ComponentTable WeightedCuts Lax633021.LinearRelaxation

variable {n l : ℕ}

structure Query (w : Fin n → ℕ) (k β : ℕ) (U L : SetOfVertices n)
    (y : MomentVector n l) : Prop where
  target : 0 < k
  positive : 0 < β
  level : β ≤ l
  lights : L ⊆ U
  heavy : ∀ v ∈ U \ L, k < β * w v
  base : value y ∅ = 1
  nonneg : ∀ A, A ⊆ U → A.card ≤ l + 2 → 0 ≤ value y A
  mono : ∀ A, A ⊆ U → A.card ≤ l + 1 → ∀ v ∈ U, value y (insert v A) ≤ value y A
  total : ∀ A, A ⊆ U → A.card ≤ l + 1 → score w U A y = (k : ℝ) * value y A

def Candidate (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop := T ⊆ U \ L ∧ T.card ≤ β ∧ 0 < value y T

def Saturated (β : ℕ) (U L : SetOfVertices n) (y : MomentVector n l)
    (T : SetOfVertices n) : Prop :=
  Candidate β U L y T ∧ ∀ v ∈ (U \ L) \ T, value y (insert v T) = 0

end Lax633021.HeavyVertices
end

-- Lax633021.TableRows
section
namespace Lax633021.TableRows

open ComponentTable

open scoped Classical

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q] [Fintype Q]
    {P : SetOfVertices n → Prop} (B : Table n m Q P) (u : Fin m → Q → ℕ)

noncomputable def start (q : Q) : WithBot ℕ := if q = 0 then 0 else ⊥

noncomputable def advance (i : Fin m) (f : Q → WithBot ℕ) (q : Q) : WithBot ℕ :=
  ((Finset.univ ×ˢ B.refs).filter fun p : Q × Q => p.1 + p.2 = q).sup
    fun p => f p.1 + ↑(u i p.2)

inductive Rows : Finset (Fin m) → (Q → WithBot ℕ) → Prop
  | base : Rows ∅ start
  | step {I f} (i : Fin m) (fresh : i ∉ I) (prev : Rows I f) :
      Rows (insert i I) (advance B u i f)

/-- The stored backpointers yield a compatible sequence meeting the final row. -/
def Winner (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∃ f, Rows B u Finset.univ f ∧
    ∀ q, B.accepts q → f q ≤ ↑(∑ i, u i (a i))

end Lax633021.TableRows
end

-- Lax633021.TargetSearch
section
namespace Lax633021.TargetSearch

/-- Try positive targets in decreasing order, falling back to the empty set. -/
def search {n : ℕ} (attempt : ℕ → Option (Finset (Fin n))) :
    ℕ → Finset (Fin n) × ℕ
  | 0 => (∅, 0)
  | k + 1 => match attempt (k + 1) with
    | some I => (I, k + 1)
    | none => search attempt k

end Lax633021.TargetSearch
end

-- Lax633021.WeightedTrace
section
namespace Lax633021.WeightedTrace

open ComponentTable WeightedCuts Lax633021.LinearRelaxation Lax633021.TargetSearch

variable {n : ℕ}

abbrev Family (n : ℕ) := SetOfVertices n → Prop

def Downward (P : Family n) := ∀ S J, S ⊆ J → P J → P S

abbrev Execution (n : ℕ) := Family n → SetOfVertices n → ℕ → Prop

/-- The table is formed by solving each child for each reference. -/
def Built (run : Execution n) (P : Family n) (T W S : SetOfVertices n) (u : ℕ) : Prop :=
  ∃ (m : ℕ) (Q : Type) (_ : AddCommMonoid Q) (_ : Fintype Q) (B : Table n m Q P)
      (X : Fin m → Q → SetOfVertices n) (b : Fin m → Q → ℕ) (a : Fin m → Q),
    (∀ i, ∀ q ∈ B.refs, run (child B i q) (X i q) (b i q)) ∧
    P B.heavy ∧ TableRows.Winner B b a ∧ T = B.heavy ∧ W = join B.part ∧
    S = B.heavy ∪ join (fun i => X i (a i)) ∧ u = ∑ i, b i (a i)

/-- Early return with heavy vertices, or a successful component test. -/
def Hit (w : Fin n → ℕ) (δ : ℚ) (run : Execution n) (P : Family n)
    (k : ℕ) (S : SetOfVertices n) : Prop :=
  (P S ∧ (1 - δ) * (k : ℚ) ≤ mass w S) ∨
    ∃ (T W : SetOfVertices n) (u l : ℕ) (A : SetOfVertices n) (y : MomentVector n l),
      Built run P T W S u ∧ 0 < value y A ∧
      score w W A y ≤ (u : ℝ) * value y A ∧
      ∃ β U L Z, HeavyVertices.Query w k β U L y ∧ HeavyVertices.Saturated β U L y T ∧
        T ⊆ A ∧ A ⊆ U ∧ A.card ≤ l + 1 ∧ Z ⊆ L ∧ W = L \ Z ∧
        score w Z A y ≤ δ * ((k : ℝ) - mass w T) * value y A

/-- The final region after the explicit constraints and heavy-set cuts.
Every point still in this region is excluded by a recorded component cut. -/
def Miss (w : Fin n → ℕ) (run : Execution n) (P : Family n) (k : ℕ) : Prop :=
  ∃ (l : ℕ) (region : Set (MomentVector n l)), hull w P k l ⊆ region ∧
    ∀ y ∈ region, ∃ T W S u A, Built run P T W S u ∧ T ⊆ A ∧ A.card ≤ l + 1 ∧
      (u : ℝ) * value y A < score w W A y

def Run (w : Fin n → ℕ) (δ : ℚ) : ℕ → Execution n
  | 0 => fun P S u => P S ∧ u = mass w S ∧ ∀ J, P J → mass w J ≤ u
  | h + 1 => fun P S u =>
    Downward P ∧ P ∅ ∧ ∃ attempt : ℕ → Option (SetOfVertices n),
      (∀ k, 0 < k → k ≤ mass w Finset.univ →
        match attempt k with
        | some X => Hit w δ (Run w δ h) P k X
        | none => Miss w (Run w δ h) P k) ∧
      search attempt (mass w Finset.univ) = (S, u)

end Lax633021.WeightedTrace
end

-- Lax633021.WeightedMachine
section
namespace Lax633021.WeightedMachine
end Lax633021.WeightedMachine
end

-- Lax633021.BufferedEllipsoid
section
namespace Lax633021.BufferedEllipsoid

open Matrix

def scale {K : Type} [Field K] {n : ℕ} (z : Fin n → K) : Fin n → K := fun i => z i / (4 * (n : K))

end Lax633021.BufferedEllipsoid
end

-- Lax633021.RationalCutBuffer
section
namespace Lax633021.RationalCutBuffer

open BufferedEllipsoid (scale)

open Matrix

def denominator {n : ℕ} (a : Fin n → ℚ) : ℕ := ∏ i, (a i).den

def integerNormal {n : ℕ} (a : Fin n → ℚ) (i : Fin n) : ℤ :=
  (a i).num * (denominator a / (a i).den : ℕ)

end Lax633021.RationalCutBuffer
end

-- Lax109476.LinearProgram
section
namespace Lax109476.LinearProgram
end Lax109476.LinearProgram
end

-- Lax109476.RationalCertificates
section
namespace Lax109476.RationalCertificates
end Lax109476.RationalCertificates
end

-- Lax109476.RationalEncoding
section
namespace Lax109476.RationalEncoding

open Lax109476.LinearProgram Lax109476.RationalCertificates

/-- Encode a reduced rational by sign, magnitude, and denominator. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

end Lax109476.RationalEncoding
end

-- Lax633021.RoundedOracleSearch
section
namespace Lax633021.RoundedOracleSearch

open BufferedEllipsoid (scale)

open Lax109476.RationalEncoding (encodeRational)

open Lax759944.BinaryWordEncoding (bitSize)

open Matrix

abbrev State (n : ℕ) := Matrix (Fin n) (Fin n) ℚ × (Fin n → ℚ)

inductive Reply (n : ℕ) (Result : Type)
  | found (answer : Result)
  | reject
  | cut (normal : Fin n → ℤ)

def rationalNormal {n : ℕ} (a : Fin n → ℤ) : Fin n → ℚ := fun i => a i

def roundDown (q : ℚ) (D : ℕ) : ℚ := (Int.floor (q * D) : ℚ) / D

def sqrtUpper (q : ℚ) (D : ℕ) : ℚ :=
  ((Nat.sqrt (Nat.ceil (q * (D : ℚ) ^ 2)) + 1 : ℕ) : ℚ) / D

def cutShape {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (a : Fin n → ℚ) :
    Matrix (Fin n) (Fin n) ℚ :=
  ((n : ℚ) ^ 2 / ((n : ℚ) ^ 2 - 1)) •
    (A - (2 / (((n : ℚ) + 1) * (a ⬝ᵥ (A *ᵥ a)))) •
      Matrix.vecMulVec (A *ᵥ a) (A *ᵥ a))

def grid (n k : ℕ) : ℕ := 2 ^ ((2 * k + 2) + (2 * n + 4) + n + 3)

def cached {n : ℕ} (state : State n) : State n :=
  let rows : Vector (Vector ℚ n) n := Vector.ofFn (fun i => Vector.ofFn (state.1 i))
  let center : Vector ℚ n := Vector.ofFn state.2
  ((fun i j => (rows.get i).get j), fun i => center.get i)

def update {n : ℕ} (k : ℕ) (state : State n) (a : Fin n → ℤ) : State n :=
  let a := rationalNormal a
  let D := grid n k
  let η : ℚ := 1 / (2 : ℚ) ^ (2 * n + 4)
  let shape := ((1 + η) ^ 2) •
    ((Matrix.of fun i j => roundDown (cutShape state.1 a i j) D) + ((n : ℚ) / D) • 1)
  let center := fun i => roundDown
    (state.2 i - (1 / (((n : ℚ) + 1) * sqrtUpper (a ⬝ᵥ (state.1 *ᵥ a)) D)) *
      (state.1 *ᵥ a) i) D
  cached (shape, center)

def scan {n : ℕ} {Result : Type} (oracle : ℕ → (Fin n → ℚ) → Reply n Result) :
    ℕ → ℕ → State n → Option Result
  | _, 0, _ => none
  | k, count + 1, state =>
    match oracle k state.2 with
    | .found answer => some answer
    | .reject => none
    | .cut a => scan oracle (k + 1) count (update k state a)

def steps (n B : ℕ) : ℕ := 4 * (n + 1) * (B * n + 1)

def search {n : ℕ} {Result : Type} (oracle : ℕ → (Fin n → ℚ) → Reply n Result)
    (B : ℕ) : Option Result := scan oracle 0 (steps n B) (1, 0)

end Lax633021.RoundedOracleSearch
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch

open Matrix Lax633021.RoundedOracleSearch Lax633021.RationalCutBuffer

variable {n d m : ℕ} {R : Type}

abbrev Row (n : ℕ) := Fin (n+1) → ℤ

abbrev Oracle (n : ℕ) (R : Type) := (Fin n → ℚ) → R ⊕ Row n

def lift (x : Fin n → ℚ) : Fin (n+1) → ℚ := Fin.cons 1 x

def eval (a : Row n) (x : Fin n → ℚ) : ℚ := rationalNormal a ⬝ᵥ lift x

def Spec (H : ℕ) (target : (Fin n → ℚ) → Prop) (good : R → Prop)
    (oracle : Oracle n R) :=
  ∀ x, match oracle x with
    | .inl r => good r
    | .inr a => (∀ i, (a i).natAbs ≤ H) ∧ 0 < eval a x ∧
        ∀ z, target z → eval a z ≤ 0

def bound (d H : ℕ) := d.factorial * (d*H^2+1)^d

def factor (d H : ℕ) := d*H*(d*bound d H)+1

def growth (d H : ℕ) := (d*H+1)*factor d H+1

def denom (d H : ℕ) := 2 * growth d H ^ (d+1)

def margin (d H : ℕ) : ℚ := 1 / (denom d H : ℚ)

def bits (n H : ℕ) := Nat.size (8*n*(n*H)*denom (n+1) H) + 2

abbrev Rows (d m : ℕ) := Fin m → Fin d → ℤ

def columns (C : Rows d m) : Matrix (Fin d) (Fin m) ℚ :=
  Matrix.of fun i j => C j i

noncomputable def project (C : Rows d m) (x : Fin d → ℚ) :=
  let A := columns C
  x - A *ᵥ ((Aᵀ * A)⁻¹ *ᵥ (Aᵀ *ᵥ x))

def unscale (y : Fin (n+1) → ℚ) (i : Fin n) := y i.succ / y 0

def separate (a : Row n) : Reply n R :=
  let v : Fin n → ℚ := fun i => a i.succ
  if ∃ i, integerNormal v i ≠ 0 then .cut (integerNormal v) else .reject

noncomputable def refineQuery (H : ℕ) (oracle : Oracle n R) (x : Fin n → ℚ) :
    ℕ → {m : ℕ} → Rows (n+1) m → Reply n R
  | 0, _, _ => .reject
  | fuel+1, _, C =>
    match oracle (unscale (project C (lift x))) with
    | .inl r => .found r
    | .inr a =>
      if margin (n+1) H ≤ eval a x then separate a
      else refineQuery H oracle x fuel (Fin.cons a C)

noncomputable def buffered (H : ℕ) (oracle : Oracle n R) (_ : ℕ) (x : Fin n → ℚ) :=
  refineQuery H oracle (fun i => 4*n*x i) (n+2) (m := 0) Fin.elim0

noncomputable def solve (H : ℕ) (oracle : Oracle n R) :=
  search (buffered H oracle) (bits n H)

end Lax633021.ExactSearch
end

-- Lax633021.InterfaceTypes
section
namespace Lax633021.InterfaceTypes

open CMSO

structure Side (b : ℕ) where
  V : Type
  [finite : Finite V]
  vertex : V → Prop
  incident : V → V → Prop
  mark : V → Fin b → Prop

attribute [instance] Side.finite

variable {b : ℕ}

end Lax633021.InterfaceTypes
end

-- Lax633021.BoundaryPieces
section
namespace Lax633021.BoundaryPieces

open CMSO

structure Piece (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  label : Fin b ↪ V

attribute [instance] Piece.finite

variable {b : ℕ}

def link (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    P.V ⊕ W → P.V ⊕ W → Prop
  | .inl x, .inl y => P.graph.Adj x y
  | .inr x, .inr y => H.Adj x y
  | .inl x, .inr y | .inr y, .inl x => ∃ i, P.label i = x ∧ edges i y

def extend (P : Piece b) {W : Type} (H : SimpleGraph W) (edges : Fin b → W → Prop) :
    SimpleGraph (P.V ⊕ W) where
  Adj := link P H edges
  symm := ⟨fun
    | .inl _, .inl _, a => SimpleGraph.Adj.symm a
    | .inr _, .inr _, a => SimpleGraph.Adj.symm a
    | .inl _, .inr _, a | .inr _, .inl _, a => a⟩
  loopless := ⟨fun
    | .inl x => P.graph.loopless.irrefl x
    | .inr x => H.loopless.irrefl x⟩

end Lax633021.BoundaryPieces
end

-- Lax633021.LinearPieces
section
namespace Lax633021.LinearPieces

open CMSO BoundaryPieces Lax228581.Treewidth

def Accept (r : ℕ) (φ : Sentence) {V : Type} (G : SimpleGraph V) : Prop :=
  HasTreewidthAtMost G r ∧ Models G φ

end Lax633021.LinearPieces
end

-- Lax633021.BoundaryTables
section
namespace Lax633021.BoundaryTables

open BoundaryPieces LinearPieces CMSO

structure Context (b : ℕ) where
  V : Type
  [finite : Finite V]
  graph : SimpleGraph V
  edges : Fin b → V → Prop

attribute [instance] Context.finite

variable {b m : ℕ}

def merge (A D : Context b) : Context b :=
  ⟨A.V ⊕ D.V,A.graph ⊕g D.graph,fun i => Sum.elim (A.edges i) (D.edges i)⟩

def base (B : SimpleGraph (Fin b)) : Piece b :=
  ⟨Fin b,B,Function.Embedding.refl _⟩

def plug (B : SimpleGraph (Fin b)) (C : Context b) : Piece b where
  V := Fin b ⊕ C.V
  graph := extend (base B) C.graph C.edges
  label := ⟨Sum.inl,Sum.inl_injective⟩

def Holds (r : ℕ) (φ : Sentence) (B : SimpleGraph (Fin b)) (C : Context b) :=
  Accept r φ (plug B C).graph

def Replaces (r : ℕ) (φ : Sentence) (B : SimpleGraph (Fin b)) (A D : Context b) :=
  ∀ C, Holds r φ B (merge D C) → Holds r φ B (merge A C)

end Lax633021.BoundaryTables
end

-- Lax633021.GraphTables
section
namespace Lax633021.GraphTables

open ComponentTable BoundaryTables CMSO

variable {n : ℕ}

noncomputable def port (B : SetOfVertices n) (i : Fin B.card) : Fin n :=
  (B.orderIsoOfFin rfl i).val

noncomputable def piece (G : SimpleGraph (Fin n)) (B X : SetOfVertices n) : Context B.card :=
  ⟨↥X,G.induce (X : Set (Fin n)),fun i v => G.Adj (port B i) v.val⟩

def Call (r : ℕ) (φ : Sentence) (G : SimpleGraph (Fin n))
    (B U : SetOfVertices n) (J : Context B.card) (X : SetOfVertices n) : Prop :=
  X ⊆ U ∧ Replaces r φ (G.comap (port B)) (piece G B X) J

end Lax633021.GraphTables
end

-- Lax455465.RationalEncoding
section
namespace Lax455465.RationalEncoding
end Lax455465.RationalEncoding
end

-- Lax633021.VertexSplitting
section
namespace Lax633021.VertexSplitting
end Lax633021.VertexSplitting
end

-- Lax633021.PowerBagBounds
section
namespace Lax633021.PowerBagBounds
end Lax633021.PowerBagBounds
end

-- Lax633021.SeparatorComponents
section
namespace Lax633021.SeparatorComponents

/-- A partition of the undeleted vertices, closed under undeleted edges. -/
structure Partition {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) (ι : Type) where
  /-- The original vertices in each part. -/
  vertices : ι → Finset (Fin n)
  /-- Parts exclude the deleted vertices. -/
  outside : ∀ i v, v ∈ vertices i → v ∉ S
  /-- Every undeleted vertex belongs to exactly one part. -/
  unique : ∀ v, v ∉ S → ∃! i, v ∈ vertices i
  /-- No undeleted edge leaves a part. -/
  closed : ∀ i u v, u ∈ vertices i → v ∉ S → G.Adj u v → v ∈ vertices i

end Lax633021.SeparatorComponents
end

-- Lax633021.RepeatedCutAccounting
section
namespace Lax633021.RepeatedCutAccounting
end Lax633021.RepeatedCutAccounting
end

-- Lax633021.ComputedSeparators
section
namespace Lax633021.ComputedSeparators

open EdgeSublinearSeparators (IsBalancedSeparator)

open Lax759944.RamPolytime (RamPolytime)

open SeparatorComponents (Partition)

open scoped NNRat

open VertexSplitting Lax455465.RationalEncoding

def ratio (B n : ℕ) : ℚ := B * ((Nat.log2 (2 * n) : ℚ) + 1)

open GraphClasses PowerBagBounds

open Entropy RepeatedCutAccounting

end Lax633021.ComputedSeparators
end

-- Lax633021.RealSeparators
section
namespace Lax633021.RealSeparators

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators Lax633021.Entropy

open Lax633021.ComputedSeparators Lax633021.SeparatorComponents

def CanSeparate (C : GraphClass) (a K B : ℕ) :=
  ∀ {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj], G ∈ C n →
    ∀ (x : Fin n → ℝ) (κ δ : ℝ) (ℓ p : ℕ),
    0 < δ → 0 < ℓ → 0 < p →
    (∀ v, 0 ≤ x v ∧ x v ≤ 1) → (∑ v, x v) = κ → 1 ≤ κ →
    edgeCost G x ≤ κ ^ 2 / p →
    48 * (ratio B n : ℝ) ≤ δ * ℓ →
    (2 * K : ℝ) * ((ℓ : ℝ) + 1) ^ (4*a+2) ≤ p → (p : ℝ) ≤ κ →
    ∃ (Z : Finset (Fin n)) (m : ℕ) (P : Partition G Z (Fin m)),
      m ≤ n+1 ∧ (∑ v ∈ Z, x v) ≤ δ*κ ∧ ∀ i, 3 * (P.vertices i).card ≤ 2*n

end Lax633021.RealSeparators
end

-- Lax633021.WeightedOracle
section
namespace Lax633021.WeightedOracle
end Lax633021.WeightedOracle
end

-- Lax633021.WeightedSearch
section
namespace Lax633021.WeightedSearch

open ComponentTable WeightedTrace WeightedCuts GraphTables

open WeightedOracle RealSeparators BoundaryTables CMSO ExactSearch

open Lax633021.GraphClasses Lax633021.LinearRelaxation

variable {n : ℕ}

def dim (n l : ℕ) := Fintype.card (Coordinate n l) + 2

noncomputable def decode (l : ℕ) (x : Fin (dim n l) → ℚ) : MomentVector n l :=
  fun A => x (Fin.castAdd 2 (Fintype.equivFin _ A))

def target (w : Fin n → ℕ) (P : Family n) (k l : ℕ) (z : Fin (dim n l) → ℚ) :=
  (∀ i, 0 ≤ z i ∧ z i ≤ 1) ∧ decode l z ∈ hull w P k l

def height (r : ℕ) (w : Fin n → ℕ) (k β : ℕ) :=
  let M := mass w Finset.univ
  2 + 2*M + k + β*(M*M) + 2*r*k*M

def Legal (r : ℕ) (w : Fin n → ℕ) (δ : ℚ) (h : ℕ) (P : Family n)
    (k β s : ℕ) (oracle : Oracle (dim n (β+s)) (SetOfVertices n)) :=
  Spec (height r w k β) (target w P k (β+s)) (Hit w δ (Run w δ h) P k) oracle

end Lax633021.WeightedSearch
end

-- Lax633021.WeightedRecursion
section
namespace Lax633021.WeightedRecursion

open ComponentTable WeightedTrace GraphTables BoundaryTables CMSO WeightedOracle

open WeightedSearch ExactSearch RealSeparators InducedSubgraph WeightedMachine

open Lax633021.GraphClasses Lax633021.EdgeSublinearSeparators

open Lax633021.WeightedIndependentSet Lax633021.RecursionDepth

def scale (n R D : ℕ) := 48 * (R+1) * (Nat.log2 (2*n)+1) * D

def order (a K ℓ : ℕ) := 2*(K+1)*(ℓ+1)^(4*a+2)

def threshold (r p D : ℕ) := 4*(r+1)*p*D

def steps (n p : ℕ) := 2*p*(Nat.log2 n+1)

variable {n : ℕ}

def Schedule (r : ℕ) (w : Fin n → ℕ) (δ : ℚ) (h : ℕ) (P : Family n)
    (β s : ℕ) (oracles : ℕ → Oracle (dim n (β+s)) (SetOfVertices n)) :=
  ∀ k, 0 < k → k ≤ mass w Finset.univ → Legal r w δ h P k β s (oracles k)

noncomputable def descend (r : ℕ) (w : Fin n → ℕ) (β s : ℕ)
    (oracles : ℕ → Oracle (dim n (β+s)) (SetOfVertices n)) :=
  Lax633021.TargetSearch.search
    (fun k => solve (height r w k β) (oracles k)) (mass w Finset.univ)

axiom branch (C : GraphClass) (hc : IsHereditary C) (a K R : ℕ)
    (sep : CanSeparate C a K R) (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (member : G ∈ C n) (r : ℕ) (φ : Sentence) (hφ : AdditiveHereditary φ)
    (w : Fin n → ℕ) (D : ℕ) (hd : 0 < D)
    (B U : SetOfVertices n) (J : Context B.card) (dis : Disjoint B U)
    (pos : ∀ v ∈ U, 0 < w v) (ok : Holds r φ (G.comap (port B)) J)
    (h : ℕ) (room : depth U.card ≤ h + 1) :
    let δ := 1/(D : ℚ)
    let p := order a K (scale n R D)
    let β := threshold r p D
    let s := steps n p
    let P := Call r φ G B U J
    let legal := Schedule r w δ h P β s
    (∃ oracles, legal oracles) ∧ ∀ oracles, legal oracles →
      let out := descend r w β s oracles
      Run w δ (h+1) P out.1 out.2

end Lax633021.WeightedRecursion
end

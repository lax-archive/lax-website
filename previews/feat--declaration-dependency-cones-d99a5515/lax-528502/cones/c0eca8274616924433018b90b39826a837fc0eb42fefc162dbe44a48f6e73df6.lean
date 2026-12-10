-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

end Lax434930.PolynomialTime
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

-- Lax528502.ColoringGadgets
section
namespace Lax528502.ColoringGadgets.Consecutive
end Lax528502.ColoringGadgets.Consecutive

namespace Lax528502.ColoringGadgets.Operation
end Lax528502.ColoringGadgets.Operation

namespace Lax528502.ColoringGadgets.Operation.Edge
end Lax528502.ColoringGadgets.Operation.Edge

namespace Lax528502.ColoringGadgets.Operation.choice
end Lax528502.ColoringGadgets.Operation.choice

namespace Lax528502.ColoringGadgets.Operation.copy
end Lax528502.ColoringGadgets.Operation.copy

namespace Lax528502.ColoringGadgets.Operation.swap
end Lax528502.ColoringGadgets.Operation.swap

namespace Lax528502.ColoringGadgets

variable {k : ℕ}

/-- A crossing-edge pattern, on either finite clique positions or their numerical labels. -/
inductive EdgePattern (α : Type)
  | copy
  | swap (left right : α)
  | choice (left right : α)
  deriving DecidableEq, Inhabited

def EdgePattern.Edge {α : Type} [LT α] (op : EdgePattern α) (p q : α) : Prop :=
  match op with
  | .copy => p < q
  | .choice l r => p < q ∧ (p,q) ≠ (l,r)
  | .swap l r => (p < q ∧ (p,q) ≠ (l,r)) ∨ (p,q) = (l,l)

end Lax528502.ColoringGadgets
end

-- Lax429075.Reductions
section
namespace Lax429075
end Lax429075

namespace Lax429075.Reductions
end Lax429075.Reductions
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth

/-- Two vertex sets are homogeneous in `G`: either every pair of vertices
across them is adjacent, or none is. -/
def Homogeneous {V : Type} (G : SimpleGraph V) (A B : Finset V) : Prop :=
  (∀ a ∈ A, ∀ b ∈ B, G.Adj a b) ∨ (∀ a ∈ A, ∀ b ∈ B, ¬ G.Adj a b)

/-- The red degree of a part `A` in a family of parts `P`: the number of
other parts of `P` that are not homogeneous with `A`. -/
noncomputable def redDegree {V : Type} (G : SimpleGraph V)
    (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ¬ Homogeneous G A B}.ncard

/-- The partition of a finite vertex type into singletons. -/
def singletonPartition (V : Type) [Fintype V] [DecidableEq V] :
    Finset (Finset V) :=
  Finset.univ.image fun v : V => ({v} : Finset V)

/-- A partition sequence of `G` in which every part has red degree at most
`d`: starting from the singleton partition, each step merges two parts into
one, until a single part remains. -/
structure PartitionSequence {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) where
  /-- The number of merge steps. -/
  stepCount : ℕ
  /-- The partition after each number of merge steps. -/
  partition : ℕ → Finset (Finset V)
  /-- The sequence starts at the singleton partition. -/
  starts : partition 0 = singletonPartition V
  /-- The sequence ends with a single part. -/
  ends : (partition stepCount).card ≤ 1
  /-- Each step merges two distinct parts into one and keeps all other
  parts. -/
  step_merges :
    ∀ i, i < stepCount → ∃ A ∈ partition i, ∃ B ∈ partition i, A ≠ B ∧
      partition (i + 1) = insert (A ∪ B) (((partition i).erase A).erase B)
  /-- Every part of every partition in the sequence has red degree at most
  `d`. -/
  redDegree_le :
    ∀ i, i ≤ stepCount → ∀ ⦃A⦄, A ∈ partition i →
      redDegree G (partition i) A ≤ d

end Lax228581.TwinWidth
end

-- Lax528502.ContractionInput
section
namespace Lax528502.ContractionInput

open Lax228581.TwinWidth

/-- The incidence matrix of a relation on numbered rows and columns. -/
noncomputable def matrix (m n : ℕ) (R : Fin m → Fin n → Prop) : List ℕ := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => if R i j then 1 else 0).flatten

/-- The graph alone, as a prefix of an instance with a contraction sequence. -/
noncomputable def graph {V : Type} {n : ℕ} (order : Fin n ≃ V) (G : SimpleGraph V) : List ℕ :=
  n :: matrix n n (fun i j => G.Adj (order i) (order j))

/-- An explicit graph and its supplied partition sequence, in the given vertex order. -/
noncomputable def encode {V : Type} [Fintype V] [DecidableEq V] {n d : ℕ} (order : Fin n ≃ V)
    (G : SimpleGraph V) (S : PartitionSequence G d) : List ℕ :=
  graph order G ++ ([S.stepCount] ++
    (List.range (S.stepCount + 1)).flatMap fun k =>
      matrix n n fun i j => ∃ B ∈ S.partition k, order i ∈ B ∧ order j ∈ B)

end Lax528502.ContractionInput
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

-- Lax528502.ColoringInstances
section
namespace Lax528502.ColoringInstances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax759944.BinaryWordEncoding

/-- Write the RAM binary encoding over 2 symbols. A separator is 1, a zero
digit is 00, and a one digit is 01. These codewords form a prefix code. -/
def binary (words : List ℕ) : Word :=
  (encode words).flatMap fun s => match s with
    | .separator => [true]
    | .zero => [false, false]
    | .one => [false, true]

/-- A graph, a witnessing 2-sequence, and the positive number of colors supplied as input. -/
structure Instance where
  n : ℕ
  graph : SimpleGraph (Fin n)
  sequence : PartitionSequence graph 2
  colors : ℕ
  positive : 0 < colors

noncomputable def Instance.words (I : Instance) : List ℕ :=
  I.colors :: ContractionInput.encode (Equiv.refl _) I.graph I.sequence

noncomputable def Instance.bits (I : Instance) : Word := binary I.words

/-- Minimum Coloring with a given 2-sequence and the color bound as part of the input. -/
def minimumColoringWithTwoSequence : Language :=
  {w | ∃ I : Instance, I.bits = w ∧ I.graph.Colorable I.colors}

end Lax528502.ColoringInstances
end

-- Lax528502.DisjointPaths
section
namespace Lax528502.DisjointPaths

open Lax434930.PolynomialTime Lax429075.Reductions

structure Instance where
  n : ℕ
  arc : Fin n → Fin n → Prop
  forward : ∀ u v, arc u v → u < v
  terminals : List (Fin n × Fin n)
  nonempty : terminals ≠ []
  distinct : (terminals.flatMap fun p => [p.1, p.2]).Nodup

/-- The order and arc matrix, then the count of terminal pairs and the pairs. -/
noncomputable def Instance.bits (I : Instance) : Word :=
  ColoringInstances.binary (I.n :: ContractionInput.matrix I.n I.n I.arc ++
    [I.terminals.length] ++ I.terminals.flatMap fun (s, t) => [s.val, t.val])

def Instance.Routable (I : Instance) : Prop :=
  ∃ paths : Fin I.terminals.length → List (Fin I.n),
    (∀ i, (paths i).head? = some (I.terminals.get i).1 ∧
      (paths i).getLast? = some (I.terminals.get i).2 ∧ (paths i).IsChain I.arc) ∧
    ∀ i j, i ≠ j → Disjoint (paths i).toFinset (paths j).toFinset

def language : Language := {w | ∃ I : Instance, I.bits = w ∧ I.Routable}

end Lax528502.DisjointPaths
end

-- Lax528502.CliqueConstruction
section
namespace Lax528502.CliqueConstruction.Aligned
end Lax528502.CliqueConstruction.Aligned

namespace Lax528502.CliqueConstruction

open ColoringGadgets

abbrev Step := EdgePattern ℕ

/-- Exchange p and q optionally, restoring every intermediate position. -/
def exchange (p q : ℕ) : List Step :=
  let moves := (List.range (q - p - 1)).map fun i =>
    EdgePattern.swap (p + i) (p + i + 1)
  moves ++ [.choice (q - 1) q] ++ moves.reverse

structure Plan where
  colors : ℕ
  steps : List Step

/-- Number sources, sinks, and old vertices, add private terminal arcs, and
process the vertices in a topological order. All positions start at 0. -/
def plan (n : ℕ) (arcs terminals : List (ℕ × ℕ)) : Plan :=
  let pairs := terminals.zipIdx
  let old := fun v => 2 * terminals.length + v
  let vertices := pairs.map (fun (_, h) => 2*h) ++ (List.range n).map old ++
    pairs.map (fun (_, h) => 2*h+1)
  let edges := pairs.map (fun ((s,_), h) => (2*h, old s)) ++
    arcs.map (fun (u,v) => (old u, old v)) ++ pairs.map (fun ((_,t), h) => (old t, 2*h+1))
  let indexed := edges.zipIdx
  let transfers := fun v (arcsAtVertex : List ((ℕ × ℕ) × ℕ)) =>
    arcsAtVertex.flatMap fun (_, i) => exchange v (vertices.length + i)
  let route := vertices.flatMap fun v =>
    transfers v (indexed.filter fun ((_,t), _) => t == v) ++
      transfers v (indexed.filter fun ((s,_), _) => s == v)
  let active := vertices.length + edges.length
  let free := (List.range active).filter fun p => !(p < 2 * pairs.length && p % 2 == 1)
  let permute := free.flatMap fun p => (free.filter (p < ·)).flatMap (exchange p)
  let swaps := pairs.map fun (_, h) => EdgePattern.swap (2*h) (2*h+1)
  ⟨active + 1, .copy :: route ++ permute ++ swaps⟩

/-- Insert at least one copy before each operation and at the closing edge.
If the left position is p, the new column has index p+2 modulo m=k−1. -/
def pad (m previous : ℕ) : List Step → List Step
  | [] => List.replicate (m - previous % m) .copy
  | step :: rest =>
    let copies := match step with
      | .copy => 1
      | .swap p _ | .choice p _ => 1 + (p % m + (m - previous % m)) % m
    List.replicate copies .copy ++ step :: pad m (previous + copies + 1) rest

/-- Delete the dummy vertex of column 0 and use the vertex numbering C−1. -/
def vertexCount (k : ℕ) (steps : List Step) : ℕ := k * (steps.length + 1) - 1

def graph (k : ℕ) (steps : List Step) : SimpleGraph (Fin (vertexCount k steps)) :=
  let column := fun (v : Fin (vertexCount k steps)) => (v.val + 1) / k
  let position := fun (v : Fin (vertexCount k steps)) => k - 1 - ((v.val + 1) % k)
  let forward := fun u v =>
    (column v = column u + 1 ∧ (steps[column u]?.getD .copy).Edge (position u) (position v)) ∨
    (column u = steps.length ∧ column v = 0 ∧ position u < position v)
  { Adj := fun u v => u ≠ v ∧ (column u = column v ∨ forward u v ∨ forward v u)
    symm := ⟨fun _ _ ⟨hne, h⟩ => ⟨hne.symm, h.elim (fun e => Or.inl e.symm)
      (fun e => Or.inr e.symm)⟩⟩
    loopless := ⟨fun _ h => h.1 rfl⟩ }

/-- The pair (a,b) means that the part represented by b joins the part
represented by a. First grow every block prefix, then merge adjacent blocks. -/
def merges (blockSize blocks : ℕ) : List (ℕ × ℕ) :=
  let grow := (List.range (blockSize - 1)).flatMap fun j =>
    (List.range blocks).reverse.map fun i => (blockSize*i, blockSize*i+j+1)
  grow ++ (List.range (blocks - 1)).map fun i => (0, blockSize*(i+1))

def representative (ms : List (ℕ × ℕ)) (v : ℕ) : ℕ :=
  ms.foldl (fun part (a,b) => if part = b then a else part) v

/-- Serialize the graph, followed by the equivalence matrix after every
prefix of the merge list, in the coloring input format. -/
noncomputable def Plan.words (P : Plan) : List ℕ :=
  let k := P.colors
  let steps := pad (k-1) 0 P.steps
  let n := vertexCount k steps
  let ms := merges (k-1) (n / (k-1))
  let partitions := (List.range (ms.length + 1)).flatMap fun i =>
    let rep := representative (ms.take i)
    ContractionInput.matrix n n fun u v => rep u.val = rep v.val
  k :: ContractionInput.graph (Equiv.refl _) (graph k steps) ++ [ms.length] ++ partitions

/-- The graph, color count, and explicit 2-sequence prescribed on a DAG input. -/
noncomputable def words (I : DisjointPaths.Instance) : List ℕ := by
  classical
  let arcs := (List.ofFn fun (u : Fin I.n) => (List.ofFn id).filterMap fun v =>
    if I.arc u v then some (u.val,v.val) else none).flatten
  exact (plan I.n arcs (I.terminals.map fun (s,t) => (s.val,t.val))).words

end Lax528502.CliqueConstruction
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

-- Lax528502.ColoringReduction
section
namespace Lax528502.ColoringReduction

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax759944.RamPolytime ColoringInstances

/-- The same reduction on the RAM and as a map on binary words. -/
axiom reduce :
    ∃ (ram : List ℕ → List ℕ) (f : Word → Word), RamPolytime ram ∧
      Nonempty (Turing.TM2ComputableInPolyTime id id f) ∧
      (∀ I : DisjointPaths.Instance, ram (I.bits.map Bool.toNat) = CliqueConstruction.words I) ∧
      ∀ x, (∃ I : ColoringInstances.Instance, ram (x.map Bool.toNat) = I.words ∧ f x = I.bits) ∧
        (x ∈ DisjointPaths.language ↔ f x ∈ minimumColoringWithTwoSequence)

end Lax528502.ColoringReduction
end

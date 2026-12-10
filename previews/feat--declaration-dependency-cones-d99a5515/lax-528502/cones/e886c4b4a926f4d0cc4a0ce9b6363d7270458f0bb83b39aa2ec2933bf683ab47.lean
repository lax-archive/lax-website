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
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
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
namespace Lax759944
end Lax759944

namespace Lax759944.BinaryWordEncoding
end Lax759944.BinaryWordEncoding

namespace Lax759944.BinaryWordEncoding.Symbol
end Lax759944.BinaryWordEncoding.Symbol

namespace Lax759944.BinaryWordEncoding.Symbol.one
end Lax759944.BinaryWordEncoding.Symbol.one

namespace Lax759944.BinaryWordEncoding.Symbol.separator
end Lax759944.BinaryWordEncoding.Symbol.separator

namespace Lax759944.BinaryWordEncoding.Symbol.zero
end Lax759944.BinaryWordEncoding.Symbol.zero
end

-- Lax528502.ColoringInstances
section
namespace Lax528502.ColoringInstances.binary
end Lax528502.ColoringInstances.binary

namespace Lax528502.ColoringInstances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax759944.BinaryWordEncoding

/-- A graph, a witnessing 2-sequence, and the positive number of colors supplied as input. -/
structure Instance where
  n : ℕ
  graph : SimpleGraph (Fin n)
  sequence : PartitionSequence graph 2
  colors : ℕ
  positive : 0 < colors

noncomputable def Instance.words (I : Instance) : List ℕ :=
  I.colors :: ContractionInput.encode (Equiv.refl _) I.graph I.sequence

end Lax528502.ColoringInstances
end

-- Lax528502.DisjointPaths
section
namespace Lax528502.DisjointPaths.Instance.bits
end Lax528502.DisjointPaths.Instance.bits

namespace Lax528502.DisjointPaths

open Lax434930.PolynomialTime Lax429075.Reductions

structure Instance where
  n : ℕ
  arc : Fin n → Fin n → Prop
  forward : ∀ u v, arc u v → u < v
  terminals : List (Fin n × Fin n)
  nonempty : terminals ≠ []
  distinct : (terminals.flatMap fun p => [p.1, p.2]).Nodup

def Instance.Routable (I : Instance) : Prop :=
  ∃ paths : Fin I.terminals.length → List (Fin I.n),
    (∀ i, (paths i).head? = some (I.terminals.get i).1 ∧
      (paths i).getLast? = some (I.terminals.get i).2 ∧ (paths i).IsChain I.arc) ∧
    ∀ i j, i ≠ j → Disjoint (paths i).toFinset (paths j).toFinset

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
namespace Lax808846
end Lax808846

namespace Lax808846.Ram
end Lax808846.Ram

namespace Lax808846.Ram.Instr
end Lax808846.Ram.Instr

namespace Lax808846.Ram.State
end Lax808846.Ram.State

namespace Lax808846.Ram.run
end Lax808846.Ram.run

namespace Lax808846.Ram.Instr.add
end Lax808846.Ram.Instr.add

namespace Lax808846.Ram.Instr.and
end Lax808846.Ram.Instr.and

namespace Lax808846.Ram.Instr.div
end Lax808846.Ram.Instr.div

namespace Lax808846.Ram.Instr.effect
end Lax808846.Ram.Instr.effect

namespace Lax808846.Ram.Instr.halt
end Lax808846.Ram.Instr.halt

namespace Lax808846.Ram.Instr.inputLength
end Lax808846.Ram.Instr.inputLength

namespace Lax808846.Ram.Instr.inputLoad
end Lax808846.Ram.Instr.inputLoad

namespace Lax808846.Ram.Instr.jeof
end Lax808846.Ram.Instr.jeof

namespace Lax808846.Ram.Instr.jump
end Lax808846.Ram.Instr.jump

namespace Lax808846.Ram.Instr.jzero
end Lax808846.Ram.Instr.jzero

namespace Lax808846.Ram.Instr.load
end Lax808846.Ram.Instr.load

namespace Lax808846.Ram.Instr.mul
end Lax808846.Ram.Instr.mul

namespace Lax808846.Ram.Instr.not
end Lax808846.Ram.Instr.not

namespace Lax808846.Ram.Instr.read
end Lax808846.Ram.Instr.read

namespace Lax808846.Ram.Instr.set
end Lax808846.Ram.Instr.set

namespace Lax808846.Ram.Instr.shiftl
end Lax808846.Ram.Instr.shiftl

namespace Lax808846.Ram.Instr.store
end Lax808846.Ram.Instr.store

namespace Lax808846.Ram.Instr.sub
end Lax808846.Ram.Instr.sub

namespace Lax808846.Ram.Instr.write
end Lax808846.Ram.Instr.write
end

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime
end Lax759944.RamPolytime
end

-- Lax528502.ColoringReduction
section
namespace Lax528502.ColoringReduction

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax759944.RamPolytime ColoringInstances

/-- The serialized clique graph carries a valid 2-sequence and is colorable
exactly when the specified directed paths exist. -/
axiom correct (I : DisjointPaths.Instance) : ∃ J : ColoringInstances.Instance,
    CliqueConstruction.words I=J.words ∧ (J.graph.Colorable J.colors ↔ I.Routable)

end Lax528502.ColoringReduction
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Tactic.DeriveFintype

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

-- Lax429075.Reductions
section
namespace Lax429075
end Lax429075

namespace Lax429075.Reductions
end Lax429075.Reductions
end

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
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
namespace Lax528502.ColoringInstances
end Lax528502.ColoringInstances

namespace Lax528502.ColoringInstances.Instance
end Lax528502.ColoringInstances.Instance

namespace Lax528502.ColoringInstances.binary
end Lax528502.ColoringInstances.binary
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

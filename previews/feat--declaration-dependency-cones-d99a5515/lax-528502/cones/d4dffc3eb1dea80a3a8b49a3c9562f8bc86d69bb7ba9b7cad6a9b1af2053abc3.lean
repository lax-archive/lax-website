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

namespace Lax528502.ColoringGadgets.EdgePattern.Edge
end Lax528502.ColoringGadgets.EdgePattern.Edge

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
namespace Lax528502
end Lax528502

namespace Lax528502.ContractionInput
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
namespace Lax528502.DisjointPaths
end Lax528502.DisjointPaths

namespace Lax528502.DisjointPaths.Instance
end Lax528502.DisjointPaths.Instance

namespace Lax528502.DisjointPaths.Instance.bits
end Lax528502.DisjointPaths.Instance.bits
end

-- Lax528502.CliqueConstruction
section
namespace Lax528502.CliqueConstruction.Aligned
end Lax528502.CliqueConstruction.Aligned

namespace Lax528502.CliqueConstruction.graph
end Lax528502.CliqueConstruction.graph

namespace Lax528502.CliqueConstruction.pad
end Lax528502.CliqueConstruction.pad

namespace Lax528502.CliqueConstruction.words
end Lax528502.CliqueConstruction.words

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

def representative (ms : List (ℕ × ℕ)) (v : ℕ) : ℕ :=
  ms.foldl (fun part (a,b) => if part = b then a else part) v

end Lax528502.CliqueConstruction
end

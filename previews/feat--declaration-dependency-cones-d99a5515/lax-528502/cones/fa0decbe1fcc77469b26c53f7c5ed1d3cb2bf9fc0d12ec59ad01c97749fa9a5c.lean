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
namespace Lax528502
end Lax528502

namespace Lax528502.ColoringGadgets
end Lax528502.ColoringGadgets

namespace Lax528502.ColoringGadgets.Consecutive
end Lax528502.ColoringGadgets.Consecutive

namespace Lax528502.ColoringGadgets.EdgePattern
end Lax528502.ColoringGadgets.EdgePattern

namespace Lax528502.ColoringGadgets.Operation
end Lax528502.ColoringGadgets.Operation

namespace Lax528502.ColoringGadgets.EdgePattern.Edge
end Lax528502.ColoringGadgets.EdgePattern.Edge

namespace Lax528502.ColoringGadgets.EdgePattern.choice
end Lax528502.ColoringGadgets.EdgePattern.choice

namespace Lax528502.ColoringGadgets.EdgePattern.copy
end Lax528502.ColoringGadgets.EdgePattern.copy

namespace Lax528502.ColoringGadgets.EdgePattern.swap
end Lax528502.ColoringGadgets.EdgePattern.swap

namespace Lax528502.ColoringGadgets.Operation.Edge
end Lax528502.ColoringGadgets.Operation.Edge

namespace Lax528502.ColoringGadgets.Operation.choice
end Lax528502.ColoringGadgets.Operation.choice

namespace Lax528502.ColoringGadgets.Operation.copy
end Lax528502.ColoringGadgets.Operation.copy

namespace Lax528502.ColoringGadgets.Operation.swap
end Lax528502.ColoringGadgets.Operation.swap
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

namespace Lax528502.CliqueConstruction.Plan
end Lax528502.CliqueConstruction.Plan

namespace Lax528502.CliqueConstruction.graph
end Lax528502.CliqueConstruction.graph

namespace Lax528502.CliqueConstruction.pad
end Lax528502.CliqueConstruction.pad

namespace Lax528502.CliqueConstruction.plan
end Lax528502.CliqueConstruction.plan

namespace Lax528502.CliqueConstruction.words
end Lax528502.CliqueConstruction.words

namespace Lax528502.CliqueConstruction

open ColoringGadgets

/-- The pair (a,b) means that the part represented by b joins the part
represented by a. First grow every block prefix, then merge adjacent blocks. -/
def merges (blockSize blocks : ℕ) : List (ℕ × ℕ) :=
  let grow := (List.range (blockSize - 1)).flatMap fun j =>
    (List.range blocks).reverse.map fun i => (blockSize*i, blockSize*i+j+1)
  grow ++ (List.range (blocks - 1)).map fun i => (0, blockSize*(i+1))

end Lax528502.CliqueConstruction
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Sum
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth
end Lax228581.Treewidth
end

-- Lax633021.CMSO
section
namespace Lax633021
end Lax633021

namespace Lax633021.CMSO
end Lax633021.CMSO
end

-- Lax560851.StructuralPresentation
section
namespace Lax560851.StructuralPresentation
end Lax560851.StructuralPresentation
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

-- Lax213208.OptimizationProblem
section
namespace Lax213208.OptimizationProblem
end Lax213208.OptimizationProblem
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021

namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax560851.StructuralCombinators
section
namespace Lax560851.StructuralCombinators
end Lax560851.StructuralCombinators
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

end Lax633021.WeightedIndependentSet
end

-- Lax633021.IndependentSetEncoding
section
namespace Lax633021.IndependentSetEncoding

open WeightedIndependentSet

open Lax560851.StructuralPresentation Lax560851.StructuralCombinators

open Lax759944.BinaryWordEncoding (bitSize)

open scoped Classical

/-- The length-`n` membership vector of the selected independent set. -/
def encodeOutput {n : ℕ} (I : Finset (Fin n)) : List ℕ :=
  List.ofFn fun v => if v ∈ I then 1 else 0

/-- A solution is written as its membership vector. -/
def output (s : Solution) : List ℕ := encodeOutput s.2

end Lax633021.IndependentSetEncoding
end

-- Lax633021.InducedSubgraph
section
namespace Lax633021.InducedSubgraph

open Lax633021 Lax633021.GraphClasses Lax633021.WeightedIndependentSet

open Lax228581.Treewidth Lax213208.OptimizationProblem CMSO

def output : Option Solution → List ℕ
  | none => []
  | some s => 1 :: IndependentSetEncoding.output s

end Lax633021.InducedSubgraph
end

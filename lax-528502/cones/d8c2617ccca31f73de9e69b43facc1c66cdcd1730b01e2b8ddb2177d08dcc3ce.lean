-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.DeriveFintype

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560
end

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth
end Lax228581.Treewidth
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime
end Lax759944.RamPolytime
end

-- Lax528502.AuxiliaryTree
section
namespace Lax528502.AuxiliaryTree

open Lax183560 Lax228581.TwinWidth Lax759944.RamPolytime

inductive Tree (V : Type)
  | leaf (v : V)
  | two (a b : Tree V)
  | three (a b c : Tree V)
  | four (a b c d : Tree V)
  | five (a b c d e : Tree V)

variable {V : Type}

end Lax528502.AuxiliaryTree
end

-- Lax528502.TreeBags
section
namespace Lax528502.TreeBags

open AuxiliaryTree Lax228581.Treewidth Lax228581.TwinWidth Lax759944.RamPolytime Lax808846.Ram

variable {V : Type}

/-- Children in the order used to serialize the auxiliary tree. -/
def children : AuxiliaryTree.Tree V → List (AuxiliaryTree.Tree V)
  | .leaf _ => []
  | .two a b => [a,b]
  | .three a b c => [a,b,c]
  | .four a b c d => [a,b,c,d]
  | .five a b c d e => [a,b,c,d,e]

/-- Tree adjacency, expressed on node labels. -/
def adjacent (x y : Option (AuxiliaryTree.Tree V)) : Prop :=
  match x, y with
  | some a, some b => b ∈ children a ∨ a ∈ children b
  | _, _ => False

variable [Fintype V] [DecidableEq V]

end Lax528502.TreeBags
end

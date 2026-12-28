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
namespace Lax183560.BranchDecompositions

inductive BinaryTree (α : Type) where
  | leaf : α → BinaryTree α
  | fork : BinaryTree α → BinaryTree α → BinaryTree α

end Lax183560.BranchDecompositions
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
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

open BranchDecompositions.BinaryTree in
/-- Resolve every node into binary forks. At a node with 5 children, the
parent edge and the first child form one of the 3 pairs of incident edges. -/
def Tree.refine : Tree V → BranchDecompositions.BinaryTree V
  | .leaf v => .leaf v
  | .two a b => fork a.refine b.refine
  | .three a b c => fork a.refine (fork b.refine c.refine)
  | .four a b c d => fork (fork a.refine b.refine) (fork c.refine d.refine)
  | .five a b c d e => fork a.refine (fork (fork b.refine c.refine) (fork d.refine e.refine))

def Tree.word {n : ℕ} (order : Fin n ≃ V) : Tree V → List ℕ
  | .leaf v => [(order.symm v).val + 2]
  | .two a b => 0 :: a.word order ++ b.word order
  | .three a b c => 0 :: a.word order ++ [1] ++ b.word order ++ c.word order
  | .four a b c d => [0, 1] ++ a.word order ++ b.word order ++ [1] ++ c.word order ++ d.word order
  | .five a b c d e =>
      0 :: a.word order ++ [1, 1] ++ b.word order ++ c.word order ++ [1] ++ d.word order ++ e.word order

def encode {n : ℕ} (order : Fin n ≃ V) (h : Option (Tree V)) : List ℕ :=
  h.elim [] (Tree.word order)

end Lax528502.AuxiliaryTree
end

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

/-- Leaves with multiplicity, in left-to-right order. -/
def BinaryTree.leaves {α : Type} : BinaryTree α → List α
  | .leaf a => [a]
  | .fork left right => left.leaves ++ right.leaves

end Lax183560.BranchDecompositions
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

-- Lax528502.ContractionInput
section
namespace Lax528502.ContractionInput

open Lax228581.TwinWidth

/-- The incidence matrix of a relation on numbered rows and columns. -/
noncomputable def matrix (m n : ℕ) (R : Fin m → Fin n → Prop) : List ℕ := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => if R i j then 1 else 0).flatten

end Lax528502.ContractionInput
end

-- Lax528502.ChainCuts
section
namespace Lax528502.ChainCuts

variable {V : Type} [Fintype V] [DecidableEq V]

/-- The outside vertices with a large independent set of neighbors inside. -/
noncomputable def heavy (G : SimpleGraph V) (X : Finset V) (k : ℕ) : Finset V := by
  classical
  exact Xᶜ.filter fun v => ∃ A ⊆ X, G.IsIndepSet (A : Set V) ∧ k < A.card ∧ ∀ a ∈ A, G.Adj a v

/-- Inside endpoints of cut edges with an outside endpoint outside H. -/
noncomputable def inside (G : SimpleGraph V) (X : Finset V) (k : ℕ) : Finset V := by
  classical
  exact X.filter fun u => ∃ v ∉ X, v ∉ heavy G X k ∧ G.Adj u v

end Lax528502.ChainCuts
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

open BranchDecompositions.BinaryTree in
/-- Resolve every node into binary forks. At a node with 5 children, the
parent edge and the first child form one of the 3 pairs of incident edges. -/
def Tree.refine : Tree V → BranchDecompositions.BinaryTree V
  | .leaf v => .leaf v
  | .two a b => fork a.refine b.refine
  | .three a b c => fork a.refine (fork b.refine c.refine)
  | .four a b c d => fork (fork a.refine b.refine) (fork c.refine d.refine)
  | .five a b c d e => fork a.refine (fork (fork b.refine c.refine) (fork d.refine e.refine))

/-- The vertices below the root of this subtree. -/
def Tree.support [DecidableEq V] (h : Tree V) : Finset V := h.refine.leaves.toFinset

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

/-- Nodes in preorder. A valid leaf labeling distinguishes all subtrees. -/
def subtrees : AuxiliaryTree.Tree V → List (AuxiliaryTree.Tree V)
  | s@(.leaf _) => [s]
  | s@(.two a b) => s :: subtrees a ++ subtrees b
  | s@(.three a b c) => s :: subtrees a ++ subtrees b ++ subtrees c
  | s@(.four a b c d) => s :: subtrees a ++ subtrees b ++ subtrees c ++ subtrees d
  | s@(.five a b c d e) => s :: subtrees a ++ subtrees b ++ subtrees c ++ subtrees d ++ subtrees e

/-- Use a single node with an empty bag for the empty graph. -/
def nodes : Option (AuxiliaryTree.Tree V) → List (Option (AuxiliaryTree.Tree V))
  | none => [none]
  | some s => (subtrees s).map some

/-- Tree adjacency, expressed on node labels. -/
def adjacent (x y : Option (AuxiliaryTree.Tree V)) : Prop :=
  match x, y with
  | some a, some b => b ∈ children a ∨ a ∈ children b
  | _, _ => False

variable [Fintype V] [DecidableEq V]

/-- The union of the inside labels of the children. -/
noncomputable def childLabels (G : SimpleGraph V) (k : ℕ)
    (cs : List (AuxiliaryTree.Tree V)) : Finset V :=
  (cs.map fun c => ChainCuts.inside G c.support k).foldr (· ∪ ·) ∅

noncomputable def bag (G : SimpleGraph V) (k : ℕ) : Option (AuxiliaryTree.Tree V) → Finset V
  | none => ∅
  | some (.leaf v) => {v}
  | some s => ChainCuts.heavy G s.support k ∪ childLabels G k (children s)

/-- The concrete incidence matrices of the tree and its bags in preorder. -/
noncomputable def word {n : ℕ} (order : Fin n ≃ V) (G : SimpleGraph V) (k : ℕ)
    (h : Option (AuxiliaryTree.Tree V)) : List ℕ :=
  let ns := nodes h
  ns.length :: ContractionInput.matrix ns.length ns.length (fun i j => adjacent (ns.get i) (ns.get j)) ++
    ContractionInput.matrix ns.length n (fun i j => order j ∈ bag G k (ns.get i))

end Lax528502.TreeBags
end

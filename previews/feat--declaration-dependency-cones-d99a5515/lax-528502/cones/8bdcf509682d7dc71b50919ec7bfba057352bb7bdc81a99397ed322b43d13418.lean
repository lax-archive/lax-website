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

/-- A valid branch tree contains each element of the ground set once. -/
def BinaryTree.Valid {α : Type} [DecidableEq α]
    (t : BinaryTree α) (ground : Finset α) : Prop :=
  t.leaves.Nodup ∧ t.leaves.toFinset = ground

end Lax183560.BranchDecompositions
end

-- Lax528502.MimWidth
section
namespace Lax528502
end Lax528502

namespace Lax528502.MimWidth
end Lax528502.MimWidth

namespace Lax528502.MimWidth.Decomposes
end Lax528502.MimWidth.Decomposes

namespace Lax528502.MimWidth.InducedMatching
end Lax528502.MimWidth.InducedMatching

namespace Lax528502.MimWidth.treeWord
end Lax528502.MimWidth.treeWord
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

end Lax228581.Treewidth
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

-- Lax528502.TreeIndependence
section
namespace Lax528502.TreeIndependence

open Lax228581.Treewidth

variable {V : Type} [DecidableEq V]

/-- Exclusion of an induced complete bipartite graph with both sides of size t. -/
def InducedBicliqueFree (G : SimpleGraph V) (t : ℕ) : Prop :=
  ¬ ∃ A B : Finset V, A.card = t ∧ B.card = t ∧ Disjoint A B ∧
    G.IsIndepSet (A : Set V) ∧ G.IsIndepSet (B : Set V) ∧
    ∀ a ∈ A, ∀ b ∈ B, G.Adj a b

end Lax528502.TreeIndependence
end

-- Lax528502.ChainCuts
section
namespace Lax528502.ChainCuts

variable {V : Type} [Fintype V] [DecidableEq V]

/-- For each chain and outside vertex, specify its neighbors on the inside. -/
structure Cover (G : SimpleGraph V) (X : Finset V) (r : ℕ) where
  neighbors : Fin r → V → Finset V
  sound : ∀ j v u, u ∈ neighbors j v → u ∈ X ∧ v ∉ X ∧ G.Adj u v
  nested : ∀ j v w, neighbors j v ⊆ neighbors j w ∨ neighbors j w ⊆ neighbors j v
  covers : ∀ u ∈ X, ∀ v ∉ X, G.Adj u v → ∃ j, u ∈ neighbors j v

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

/-- A predicate holds below every node, including the root. -/
def Tree.All (P : Tree V → Prop) : Tree V → Prop
  | h@(.leaf _) => P h
  | h@(.two a b) => P h ∧ a.All P ∧ b.All P
  | h@(.three a b c) => P h ∧ a.All P ∧ b.All P ∧ c.All P
  | h@(.four a b c d) => P h ∧ a.All P ∧ b.All P ∧ c.All P ∧ d.All P
  | h@(.five a b c d e) => P h ∧ a.All P ∧ b.All P ∧ c.All P ∧ d.All P ∧ e.All P

/-- A hierarchy of the vertex set together with the 4-chain property at each cut. -/
def Certified [Fintype V] [DecidableEq V] (G : SimpleGraph V) : Option (Tree V) → Prop
  | none => IsEmpty V
  | some h => h.refine.Valid Finset.univ ∧ h.All fun s => Nonempty (ChainCuts.Cover G s.support 4)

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

/-- Node positions are the numbering used on the output tape. -/
abbrev Position (h : Option (AuxiliaryTree.Tree V)) := Fin (nodes h).length

/-- The stated bags on the specified tree form a tree decomposition of G. -/
axiom decomposition (G : SimpleGraph V) (t : ℕ) (ht : 2 ≤ t)
    (hfree : TreeIndependence.InducedBicliqueFree G t)
    (h : Option (AuxiliaryTree.Tree V)) (hc : Certified G h) :
    ∃ (D : TreeDecomposition G) (number : Position h ≃ D.Node),
      (∀ i j, D.tree.Adj (number i) (number j) ↔ adjacent ((nodes h).get i) ((nodes h).get j)) ∧
      ∀ i, D.bag (number i) = bag G (4 * (t - 1)) ((nodes h).get i)

end Lax528502.TreeBags
end

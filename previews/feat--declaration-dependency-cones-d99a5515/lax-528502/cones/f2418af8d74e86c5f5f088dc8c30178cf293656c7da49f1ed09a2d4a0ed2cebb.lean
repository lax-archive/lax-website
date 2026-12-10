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

/-- Maximum cut value among the cuts at the nodes of a branch tree. -/
def BinaryTree.cutWidth {α : Type} [DecidableEq α]
    (measure : Finset α → ℕ) : BinaryTree α → ℕ
  | .leaf a => measure {a}
  | .fork left right =>
      max (measure ((left.leaves ++ right.leaves).toFinset))
        (max (left.cutWidth measure) (right.cutWidth measure))

end Lax183560.BranchDecompositions
end

-- Lax528502.MimWidth
section
namespace Lax528502.MimWidth.treeWord
end Lax528502.MimWidth.treeWord

namespace Lax528502.MimWidth

open Lax183560

variable {V : Type} [Fintype V] [DecidableEq V]

/-- Pairs are oriented from the cut side to its complement. Between the two
endpoint sets, the only edges are the matching pairs themselves. -/
structure InducedMatching (G : SimpleGraph V) (X : Finset V) (M : Finset (V × V)) : Prop where
  sides : ∀ e ∈ M, e.1 ∈ X ∧ e.2 ∉ X
  induced : ∀ e ∈ M, ∀ f ∈ M, G.Adj e.1 f.2 ↔ e = f

/-- The largest induced matching across a cut. -/
noncomputable def cutMim (G : SimpleGraph V) (X : Finset V) : ℕ := by
  classical
  exact (Finset.univ.filter (InducedMatching G X)).sup Finset.card

/-- A branch decomposition of width at most the specified bound. The empty
tree is available precisely when the vertex type is empty. -/
def Decomposes (G : SimpleGraph V) (k : ℕ) : Option (BranchDecompositions.BinaryTree V) → Prop
  | none => IsEmpty V
  | some T => T.Valid Finset.univ ∧ T.cutWidth (cutMim G) ≤ k

end Lax528502.MimWidth
end

-- Lax228581.Treewidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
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

-- Lax528502.BinaryRefinement
section
namespace Lax528502.BinaryRefinement

open AuxiliaryTree

axiom width_le_eight {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V)
    (h : Option (AuxiliaryTree.Tree V)) (hc : Certified G h) :
    MimWidth.Decomposes G 8 (h.map AuxiliaryTree.Tree.refine)

end Lax528502.BinaryRefinement
end

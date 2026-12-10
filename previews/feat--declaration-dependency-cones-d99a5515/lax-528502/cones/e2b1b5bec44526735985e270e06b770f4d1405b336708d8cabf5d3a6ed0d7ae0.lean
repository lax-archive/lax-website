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

namespace Lax183560.BranchDecompositions
end Lax183560.BranchDecompositions

namespace Lax183560.BranchDecompositions.BinaryTree
end Lax183560.BranchDecompositions.BinaryTree

namespace Lax183560.BranchDecompositions.BinaryTree.fork
end Lax183560.BranchDecompositions.BinaryTree.fork

namespace Lax183560.BranchDecompositions.BinaryTree.leaf
end Lax183560.BranchDecompositions.BinaryTree.leaf

namespace Lax183560.BranchDecompositions.BinaryTree.leaves
end Lax183560.BranchDecompositions.BinaryTree.leaves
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
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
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
end Lax528502.ChainCuts

namespace Lax528502.ChainCuts.Cover
end Lax528502.ChainCuts.Cover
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
end Lax528502.AuxiliaryTree

namespace Lax528502.AuxiliaryTree.Certified
end Lax528502.AuxiliaryTree.Certified

namespace Lax528502.AuxiliaryTree.Tree
end Lax528502.AuxiliaryTree.Tree

namespace Lax528502.AuxiliaryTree.Tree.All
end Lax528502.AuxiliaryTree.Tree.All

namespace Lax528502.AuxiliaryTree.Tree.five
end Lax528502.AuxiliaryTree.Tree.five

namespace Lax528502.AuxiliaryTree.Tree.four
end Lax528502.AuxiliaryTree.Tree.four

namespace Lax528502.AuxiliaryTree.Tree.leaf
end Lax528502.AuxiliaryTree.Tree.leaf

namespace Lax528502.AuxiliaryTree.Tree.refine
end Lax528502.AuxiliaryTree.Tree.refine

namespace Lax528502.AuxiliaryTree.Tree.three
end Lax528502.AuxiliaryTree.Tree.three

namespace Lax528502.AuxiliaryTree.Tree.two
end Lax528502.AuxiliaryTree.Tree.two
end

-- Lax528502.Fringes
section
namespace Lax528502.Fringes

open Lax228581.TwinWidth

variable {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V)

/-- Red adjacency at a partition. -/
def Red (P : Finset (Finset V)) (A B : Finset V) : Prop :=
  A ∈ P ∧ B ∈ P ∧ A ≠ B ∧ ¬ Homogeneous G A B

/-- The two other red neighbors are distinct and nonadjacent precisely in
the path and long-cycle cases of a red graph of maximum degree 2. -/
def Selected (P : Finset (Finset V)) (B C : Finset V) : Prop :=
  Red G P B C ∧ ∃ A D, Red G P A B ∧ Red G P C D ∧
    A ≠ C ∧ B ≠ D ∧ A ≠ D ∧ ¬ Red G P A D

/-- Red edges between earlier parts contained in the two current parts. -/
noncomputable def lifts (P : Finset (Finset V)) (B C : Finset V) : Finset (Finset V × Finset V) := by
  classical
  exact (P ×ˢ P).filter fun e => e.1 ⊆ B ∧ e.2 ⊆ C ∧ Red G P e.1 e.2

def Continues (P : Finset (Finset V)) (B C : Finset V) : Prop :=
  ∃ e, lifts G P B C = {e} ∧ redDegree G P e.1 = 2 ∧ redDegree G P e.2 = 2

/-- The last earlier partition where tracing the unique degree-2 edge stops.
At that partition collect the endpoints of red degree 1. -/
noncomputable def fringe (S : PartitionSequence G 2) (i : ℕ) (B C : Finset V) : Finset V := by
  classical
  let stops := (Finset.range i).filter fun j => ¬ Continues G (S.partition j) B C
  exact if hs : stops.Nonempty then
    let P := S.partition (stops.max' hs)
    (lifts G P B C).biUnion fun e =>
      (if redDegree G P e.1 = 1 then e.1 else ∅) ∪ (if redDegree G P e.2 = 1 then e.2 else ∅)
  else ∅

/-- Each vertex is moved at most once, from the part containing it. -/
def Receives (S : PartitionSequence G 2) (i : ℕ) (v : V) (Q : Finset V) : Prop :=
  ∃ P ∈ S.partition i, v ∈ P ∧
    ((Selected G (S.partition i) P Q ∧ v ∈ fringe G S i P Q) ∨
     (Q = P ∧ ¬ ∃ R, Selected G (S.partition i) P R ∧ v ∈ fringe G S i P R))

/-- Group the receivers by red connectivity after deleting selected edges. -/
noncomputable def auxiliary (S : PartitionSequence G 2) (i : ℕ) : Finset (Finset V) := by
  classical
  let P := S.partition i
  let remaining := fun A B => Red G P A B ∧ ¬ Selected G P A B
  let part := fun R => Finset.univ.filter fun v =>
    ∃ Q, Receives G S i v Q ∧ Relation.ReflTransGen remaining Q R
  exact (P.image part).erase ∅

end Lax528502.Fringes
end

-- Lax528502.PartitionHierarchy
section
namespace Lax528502.PartitionHierarchy.FromPartitions
end Lax528502.PartitionHierarchy.FromPartitions

namespace Lax528502.PartitionHierarchy

open Lax228581.TwinWidth Lax759944.RamPolytime AuxiliaryTree

variable {V : Type} [Fintype V] [DecidableEq V]

/-- The order, the number of stages, and the auxiliary equivalence matrices in stage order. -/
noncomputable def tables {n : ℕ} (order : Fin n ≃ V) (G : SimpleGraph V) (S : PartitionSequence G 2) :
    List ℕ :=
  n :: (S.stepCount+1) :: (List.range (S.stepCount+1)).flatMap fun i =>
    ContractionInput.matrix n n fun a b => ∃ X ∈ Fringes.auxiliary G S i, order a ∈ X ∧ order b ∈ X

end Lax528502.PartitionHierarchy
end

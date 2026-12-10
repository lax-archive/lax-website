-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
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

/-- The graph alone, as a prefix of an instance with a contraction sequence. -/
noncomputable def graph {V : Type} {n : ℕ} (order : Fin n ≃ V) (G : SimpleGraph V) : List ℕ :=
  n :: matrix n n (fun i j => G.Adj (order i) (order j))

/-- An explicit graph and its supplied partition sequence, in the given vertex order. -/
noncomputable def encode {V : Type} [Fintype V] [DecidableEq V] {n d : ℕ} (order : Fin n ≃ V)
    (G : SimpleGraph V) (S : PartitionSequence G d) : List ℕ :=
  graph order G ++ ([S.stepCount] ++
    (List.range (S.stepCount + 1)).flatMap fun k =>
      matrix n n fun i j => ∃ B ∈ S.partition k, order i ∈ B ∧ order j ∈ B)

end Lax528502.ContractionInput
end

-- Lax528502.GraphProblems
section
namespace Lax528502
end Lax528502

namespace Lax528502.GraphProblems
end Lax528502.GraphProblems

namespace Lax528502.GraphProblems.Problem
end Lax528502.GraphProblems.Problem

namespace Lax528502.GraphProblems.Problem.AtLeastAsGood
end Lax528502.GraphProblems.Problem.AtLeastAsGood

namespace Lax528502.GraphProblems.Problem.connectedDominating
end Lax528502.GraphProblems.Problem.connectedDominating

namespace Lax528502.GraphProblems.Problem.dominating
end Lax528502.GraphProblems.Problem.dominating

namespace Lax528502.GraphProblems.Problem.independentDominating
end Lax528502.GraphProblems.Problem.independentDominating

namespace Lax528502.GraphProblems.Problem.longestInducedPath
end Lax528502.GraphProblems.Problem.longestInducedPath

namespace Lax528502.GraphProblems.Problem.subsetFeedback
end Lax528502.GraphProblems.Problem.subsetFeedback

namespace Lax528502.GraphProblems.Problem.totalDominating
end Lax528502.GraphProblems.Problem.totalDominating

namespace Lax528502.GraphProblems.Problem.weightedFeedback
end Lax528502.GraphProblems.Problem.weightedFeedback

namespace Lax528502.GraphProblems.Problem.words
end Lax528502.GraphProblems.Problem.words
end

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

-- Lax528502.TreeIndependence
section
namespace Lax528502.TreeIndependence
end Lax528502.TreeIndependence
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

-- Lax528502.DecompositionAlgorithms
section
namespace Lax528502.DecompositionAlgorithms.PolynomialTimeAlgorithm
end Lax528502.DecompositionAlgorithms.PolynomialTimeAlgorithm

namespace Lax528502.DecompositionAlgorithms

open Lax183560 Lax228581.TwinWidth Lax228581.Treewidth

open Lax759944.RamPolytime Lax808846.Ram

/-- A finite graph, its vertex numbering, and a witnessing contraction sequence. -/
structure GraphWithTwoSequence where
  Vertex : Type
  [finiteVertices : Fintype Vertex]
  [decidableVertices : DecidableEq Vertex]
  n : ℕ
  order : Fin n ≃ Vertex
  graph : SimpleGraph Vertex
  sequence : PartitionSequence graph 2

attribute [instance] GraphWithTwoSequence.finiteVertices GraphWithTwoSequence.decidableVertices

/-- A graph already numbered by the vertices of its contraction sequence. -/
noncomputable def numberedSequenceInput {n : ℕ} {G : SimpleGraph (Fin n)}
    (sequence : PartitionSequence G 2) : List ℕ :=
  ContractionInput.encode (Equiv.refl _) G sequence

end Lax528502.DecompositionAlgorithms
end

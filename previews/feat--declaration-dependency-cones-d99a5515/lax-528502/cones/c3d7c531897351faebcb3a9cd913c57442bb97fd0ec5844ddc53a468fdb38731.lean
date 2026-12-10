-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

/-- Languages whose Boolean characteristic functions are computable in polynomial time. -/
def P : Set Language :=
  {L | ∃ f : Word → Bool,
    (∀ w, f w = true ↔ w ∈ L) ∧
    Nonempty (Turing.TM2ComputableInPolyTime id Computability.encodeBool f)}

end Lax434930.PolynomialTime
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair

namespace Lax434930.Certificates

open PolynomialTime

/-- A self-delimiting encoding of the first string, followed by the second. -/
def pair : Word → Word → Word
  | [], y => true :: y
  | b :: x, y => false :: b :: pair x y

end Lax434930.Certificates
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime

open PolynomialTime Certificates

/-- Languages with polynomially bounded, polynomial-time verifiable certificates. -/
def NP : Set Language :=
  {A | ∃ V : Language, V ∈ P ∧ ∃ p : Polynomial ℕ, ∀ x : Word,
    x ∈ A ↔ ∃ y : Word, y.length ≤ p.eval x.length ∧ pair x y ∈ V}

end Lax434930.NondeterministicPolynomialTime
end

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

-- Lax429075.Reductions
section
namespace Lax429075
end Lax429075

namespace Lax429075.Reductions
end Lax429075.Reductions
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

end Lax759944.BinaryWordEncoding
end

-- Lax528502.ColoringInstances
section
namespace Lax528502.ColoringInstances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax759944.BinaryWordEncoding

/-- Write the RAM binary encoding over 2 symbols. A separator is 1, a zero
digit is 00, and a one digit is 01. These codewords form a prefix code. -/
def binary (words : List ℕ) : Word :=
  (encode words).flatMap fun s => match s with
    | .separator => [true]
    | .zero => [false, false]
    | .one => [false, true]

/-- A graph, a witnessing 2-sequence, and the positive number of colors supplied as input. -/
structure Instance where
  n : ℕ
  graph : SimpleGraph (Fin n)
  sequence : PartitionSequence graph 2
  colors : ℕ
  positive : 0 < colors

noncomputable def Instance.words (I : Instance) : List ℕ :=
  I.colors :: ContractionInput.encode (Equiv.refl _) I.graph I.sequence

noncomputable def Instance.bits (I : Instance) : Word := binary I.words

/-- Minimum Coloring with a given 2-sequence and the color bound as part of the input. -/
def minimumColoringWithTwoSequence : Language :=
  {w | ∃ I : Instance, I.bits = w ∧ I.graph.Colorable I.colors}

end Lax528502.ColoringInstances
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
namespace Lax528502.CliqueConstruction
end Lax528502.CliqueConstruction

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

-- Lax528502.ColoringReduction
section
namespace Lax528502.ColoringReduction

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax759944.RamPolytime ColoringInstances

/-- Verifying a supplied sequence and a coloring gives membership in NP. -/
axiom membership : minimumColoringWithTwoSequence ∈ NP

end Lax528502.ColoringReduction
end

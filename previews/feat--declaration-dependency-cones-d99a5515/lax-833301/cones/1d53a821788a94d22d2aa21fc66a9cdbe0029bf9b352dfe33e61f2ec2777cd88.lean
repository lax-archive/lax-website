-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

-- Lax183560.PathDecomposition
section
namespace Lax183560.PathDecomposition

/-- A path decomposition indexed by a finite linear order. -/
structure PathDecomposition {V : Type} (G : SimpleGraph V) where
  length : ℕ
  bag : Fin length → Finset V
  vertex_mem_bag : ∀ v : V, ∃ i, v ∈ bag i
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v →
    ∃ i, u ∈ bag i ∧ v ∈ bag i
  bag_indices_interval : ∀ v : V, ∀ i j l : Fin length,
    (i ≤ j ∧ j ≤ l ∧ v ∈ bag i ∧ v ∈ bag l) → v ∈ bag j

end Lax183560.PathDecomposition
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

/-- `G` has a partition sequence in which every part has red degree at most
`d`. -/
def HasTwinWidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) : Prop :=
  Nonempty (PartitionSequence G d)

/-- The twin-width of a finite simple graph: the least `d` such that the
graph has a partition sequence in which every part has red degree at most
`d`. -/
noncomputable def twinWidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {d | HasTwinWidthAtMost G d}

end Lax228581.TwinWidth
end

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

-- Lax429075.CNF
section
namespace Lax429075
end Lax429075

namespace Lax429075.CNF
end Lax429075.CNF

namespace Lax429075.CNF.Literal
end Lax429075.CNF.Literal
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding.decodeCNF
end Lax429075.Encoding.decodeCNF

namespace Lax429075.Encoding.encodeList
end Lax429075.Encoding.encodeList

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat

namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeNat (n : ℕ) : Word := List.replicate n true ++ [false]

end Lax429075.Encoding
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

-- Lax833301.Instances
section
namespace Lax833301.Instances

open Lax183560.PathDecomposition Lax228581.TwinWidth Lax434930.PolynomialTime

open Lax434930.NondeterministicPolynomialTime

abbrev Poly (f : Word → Word) := Nonempty (Turing.TM2ComputableInPolyTime id id f)

structure Input where
  n : ℕ
  graph : SimpleGraph (Fin n)
  path : PathDecomposition graph

/-- The path decomposition supplied with the input has width at most `p`. -/
def SuppliedPathDecompositionHasWidthAtMost (p : ℕ) (input : Input) : Prop :=
  ∀ i, (input.path.bag i).card ≤ p + 1

noncomputable def encode {n : ℕ} (G : SimpleGraph (Fin n)) (m : ℕ)
    (bags : Fin m → Finset (Fin n)) : Word := by
  classical
  exact Lax429075.Encoding.encodeNat n ++
    (List.ofFn fun i => List.ofFn fun j => decide (G.Adj i j)).flatten ++
    Lax429075.Encoding.encodeNat m ++
    (List.ofFn fun i => List.ofFn fun v : Fin n => decide (v ∈ bags i)).flatten

noncomputable def Input.bits (J : Input) : Word := encode J.graph J.path.length J.path.bag

/-- Every language in NP reduces in polynomial time to distinguishing the graph
properties `yes` and `no`. Every output includes a decomposition satisfying `onInputs`. -/
def NPHardToDistinguish (onInputs : Input → Prop)
    (yes no : {n : ℕ} → SimpleGraph (Fin n) → Prop) : Prop :=
  ∀ A : Language, A ∈ NP → ∃ f : Word → Word, Poly f ∧
    ∀ x, ∃ input : Input, f x = input.bits ∧ onInputs input ∧
      (x ∈ A → yes input.graph) ∧ (x ∉ A → no input.graph)

end Lax833301.Instances
end

-- Lax833301.GapHardness
section
namespace Lax833301.GapHardness

open Lax833301.Instances Lax228581.TwinWidth

axiom hardness (c : ℝ) (hc : 1 ≤ c) :
  ∃ k p : ℕ, 0 < k ∧ 0 < p ∧
    NPHardToDistinguish
      (onInputs := SuppliedPathDecompositionHasWidthAtMost p)
      (yes := fun G => twinWidth G ≤ k)
      (no := fun G => twinWidth G > c * k)

end Lax833301.GapHardness
end

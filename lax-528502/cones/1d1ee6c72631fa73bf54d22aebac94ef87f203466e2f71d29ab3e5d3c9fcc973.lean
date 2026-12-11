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

-- Lax759944.RamPolytime
section
namespace Lax759944.RamPolytime
end Lax759944.RamPolytime
end

-- Lax528502.AuxiliaryTree
section
namespace Lax528502.AuxiliaryTree
end Lax528502.AuxiliaryTree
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
namespace Lax528502.PartitionHierarchy

open Lax228581.TwinWidth Lax759944.RamPolytime AuxiliaryTree

variable {V : Type} [Fintype V] [DecidableEq V]

/-- The old auxiliary blocks contained in the specified new block. -/
noncomputable def constituents (G : SimpleGraph V) (S : PartitionSequence G 2) (i : ℕ)
    (Y : Finset V) : Finset (Finset V) := by
  classical
  exact (Fringes.auxiliary G S i).filter (· ⊆ Y)

/-- Each new block is the union of at most 5 old blocks. -/
axiom child_bound (G : SimpleGraph V) (S : PartitionSequence G 2) (i : ℕ) (hi : i < S.stepCount)
    (Y : Finset V) (hy : Y ∈ Fringes.auxiliary G S (i+1)) :
    (constituents G S i Y).card ≤ 5 ∧ (constituents G S i Y).biUnion id = Y

end Lax528502.PartitionHierarchy
end

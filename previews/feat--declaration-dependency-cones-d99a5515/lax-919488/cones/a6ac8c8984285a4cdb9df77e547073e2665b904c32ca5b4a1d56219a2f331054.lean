-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Topology.Constructions.SumProd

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

end Lax228581.TwinWidth
end

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

def Diagram.dual {d : ℕ} {V E : Type} (T : Diagram d V E) : SimpleGraph V where
  Adj u v := u ≠ v ∧ ∃ e b, (T.side e b).cell = u ∧ (T.side e (!b)).cell = v
  symm := by
    constructor
    rintro u v ⟨ne,e,b,hu,hv⟩
    exact ⟨ne.symm,e,!b,hv,by simpa using hu⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax919488.FacePairings
end

-- Lax919488.MultigraphTwinWidth
section
namespace Lax919488.MultigraphTwinWidth

open FacePairings Lax228581.TwinWidth

noncomputable section

def edgeMultiplicity {d : ℕ} {V E : Type} [Fintype E] (T : Diagram d V E) (u v : V) : ℕ := by
  classical
  exact (Finset.univ.filter fun e =>
    ∃ b, (T.side e b).cell = u ∧ (T.side e (!b)).cell = v).card

structure Entry where
  black : ℕ
  red : ℕ
  deriving DecidableEq

def combine (a b : Entry) : Entry :=
  if 0 < a.black ∧ 0 < b.black then ⟨1,0⟩
  else if a = ⟨0,0⟩ ∧ b = ⟨0,0⟩ then ⟨0,0⟩ else ⟨0,1⟩

structure ContractionSequence {d : ℕ} {V E : Type} [Fintype V] [Fintype E] [DecidableEq V]
    (T : Diagram d V E) (k : ℕ) where
  steps : ℕ
  parts : ℕ → Finset (Finset V)
  edges : ℕ → Finset V → Finset V → Entry
  symmetric : ∀ i A B, edges i A B = edges i B A
  initial : parts 0 = singletonPartition V
  initialEdges : ∀ u v, edges 0 {u} {v} = ⟨edgeMultiplicity T u v,0⟩
  final : (parts steps).card ≤ 1
  merge : ∀ i < steps, ∃ A ∈ parts i, ∃ B ∈ parts i, A ≠ B ∧
    let rest := ((parts i).erase A).erase B
    let C := A ∪ B
    parts (i+1) = insert C rest ∧ edges (i+1) C C = ⟨0,0⟩ ∧
    (∀ D ∈ rest, edges (i+1) C D = combine (edges i A D) (edges i B D)) ∧
    ∀ D ∈ rest, ∀ F ∈ rest, edges (i+1) D F = edges i D F
  width : ∀ i ≤ steps, ∀ A ∈ parts i, ∑ B ∈ parts i, (edges i A B).red ≤ k

def WidthAtMost {d : ℕ} {V E : Type} [Fintype V] [Fintype E] [DecidableEq V]
    (T : Diagram d V E) (k : ℕ) : Prop := Nonempty (ContractionSequence T k)

axiom lift_sequence {d : ℕ} {V E : Type} [Fintype V] [Fintype E] [DecidableEq V]
    (T : Diagram d V E) {k : ℕ} (h : HasTwinWidthAtMost T.dual k) : WidthAtMost T k

end

end Lax919488.MultigraphTwinWidth
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers.Matchings
end Lax956329.PermutationCovers.Matchings

namespace Lax956329.PermutationCovers.graph
end Lax956329.PermutationCovers.graph

namespace Lax956329.PermutationCovers

/-- The usual local criterion for a uniform finite graph cover. -/
structure IsCover {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W)
    (f : V → W) (r : ℕ) : Prop where
  fiber : ∀ y, Nat.card {x // f x = y} = r
  maps_edges : ∀ {x y}, G.Adj x y → H.Adj (f x) (f y)
  lift_unique : ∀ x y, H.Adj (f x) y → ∃! z, G.Adj x z ∧ f z = y

end Lax956329.PermutationCovers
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

-- Lax434930.PolynomialTime
section
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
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
namespace Lax429075.Encoding
end Lax429075.Encoding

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
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates

namespace Lax434930.Certificates.pair
end Lax434930.Certificates.pair

namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance

namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

def DegreeLE {V : Type} (G : SimpleGraph V) (d : ℕ) : Prop :=
  ∀ v, (G.neighborSet v).ncard ≤ d

end Lax956329.Instances
end

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision

open Instances

abbrev Edge (K : Graph) := {p : Fin K.n × Fin K.n // p.1 < p.2 ∧ K.graph.Adj p.1 p.2}

abbrev Vertex (K : Graph) (l : ℕ) := Fin K.n ⊕ (Edge K × Fin (2 * l))

/-- Orient every old edge from its smaller endpoint to its larger one. -/
def forward (K : Graph) (l : ℕ) : Vertex K l → Vertex K l → Prop
  | .inl u, .inl v => l = 0 ∧ K.graph.Adj u v
  | .inl u, .inr (e, i) => u = e.val.1 ∧ i.val = 0
  | .inr (e, i), .inl v => v = e.val.2 ∧ i.val + 1 = 2 * l
  | .inr (e, i), .inr (f, j) => e = f ∧ i.val + 1 = j.val

def graph (K : Graph) (l : ℕ) : SimpleGraph (Vertex K l) := SimpleGraph.fromRel (forward K l)

end Lax956329.Subdivision
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence

open Lax228581.TwinWidth Instances

noncomputable def degree {V : Type} (G : SimpleGraph V) (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ∃ u ∈ A, ∃ v ∈ B, G.Adj u v}.ncard

def Bounded {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V) (d : ℕ) : Prop :=
  ∃ S : PartitionSequence G d, ∀ i ≤ S.stepCount, ∀ A ∈ S.partition i, degree G (S.partition i) A ≤ d

end Lax956329.SupportSequence
end

-- Lax956329.CoverTowers
section
namespace Lax956329.CoverTowers.Tower.bits
end Lax956329.CoverTowers.Tower.bits

namespace Lax956329.CoverTowers

open Instances Lax434930.PolynomialTime

/-- A uniform finite cover, expressed by the neighbor bijection at every vertex. -/
structure Cover (b : ℕ) (upper lower : Graph) where
  sheets : ℕ
  positive : 0 < sheets
  bounded : sheets ≤ b
  proj : Fin upper.n → Fin lower.n
  covering : PermutationCovers.IsCover upper.graph lower.graph proj sheets

inductive Tower (b : ℕ) (base : Graph) : Graph → Type
  | root : Tower b base base
  | step {upper lower : Graph} : Tower b base lower → Cover b upper lower → Tower b base upper

structure Piece (b : ℕ) (base : Graph) where
  top : Graph
  tower : Tower b base top
  K : Graph
  inclusion : K.graph →g top.graph
  injective : Function.Injective inclusion

/-- The same even subdivision length gives a support-degree bound at every tower height. -/
axiom support (base : Graph) (degree : DegreeLE base.graph 4) (b : ℕ) :
    ∃ l : ℕ, 0 < l ∧ ∀ Q : Piece b base,
      letI := Fintype.ofFinite (Subdivision.Vertex Q.K l)
      letI := Classical.decEq (Subdivision.Vertex Q.K l)
      SupportSequence.Bounded (Subdivision.graph Q.K l) 4

end Lax956329.CoverTowers
end

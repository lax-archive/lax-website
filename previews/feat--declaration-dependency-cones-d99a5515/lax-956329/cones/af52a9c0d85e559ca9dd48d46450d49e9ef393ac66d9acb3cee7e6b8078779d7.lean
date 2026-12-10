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
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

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
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

abbrev Poly (f : Word → Word) := Nonempty (Turing.TM2ComputableInPolyTime id id f)

abbrev numeral := Lax429075.Encoding.encodeNat

noncomputable def matrix (n : ℕ) (R : Fin n → Fin n → Prop) : Word := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => decide (R i j)).flatten

noncomputable def Graph.bits (H : Graph) : Word :=
  numeral H.n ++ matrix H.n H.graph.Adj

structure Instance extends Graph where
  sequence : PartitionSequence graph 4
  k : ℕ
  positive : 0 < k

noncomputable def Instance.bits (I : Instance) : Word :=
  numeral I.k ++ I.toGraph.bits ++ numeral I.sequence.stepCount ++
    (List.range (I.sequence.stepCount + 1)).flatMap fun j =>
      matrix I.n fun u v => ∃ B ∈ I.sequence.partition j, u ∈ B ∧ v ∈ B

end Lax956329.Instances
end

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision
end Lax956329.Subdivision

namespace Lax956329.Subdivision.forward
end Lax956329.Subdivision.forward
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence

open Lax228581.TwinWidth Instances

noncomputable def degree {V : Type} (G : SimpleGraph V) (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ∃ u ∈ A, ∃ v ∈ B, G.Adj u v}.ncard

noncomputable def restrictionInput (I : Instance) (K : Graph) (f : K.graph →g I.graph) :=
  K.bits ++ ((List.ofFn fun v => numeral (f v).val).flatten ++ I.bits)

/-- Filter the supplied support-bounded sequence through an explicit subgraph inclusion.
The machine writes only genuine merges, and retains the given vertex numbering and threshold. -/
axiom restriction : ∃ g : Lax434930.PolynomialTime.Word → Lax434930.PolynomialTime.Word, Poly g ∧
    ∀ (I : Instance) (K : Graph) (f : K.graph →g I.graph), Function.Injective f →
      (∀ j ≤ I.sequence.stepCount, ∀ A ∈ I.sequence.partition j, degree I.graph (I.sequence.partition j) A ≤ 4) →
      ∃ S : PartitionSequence K.graph 4,
        (∀ j ≤ S.stepCount, ∀ A ∈ S.partition j, degree K.graph (S.partition j) A ≤ 4) ∧
        g (restrictionInput I K f) = (⟨K,S,I.k,I.positive⟩ : Instance).bits

end Lax956329.SupportSequence
end

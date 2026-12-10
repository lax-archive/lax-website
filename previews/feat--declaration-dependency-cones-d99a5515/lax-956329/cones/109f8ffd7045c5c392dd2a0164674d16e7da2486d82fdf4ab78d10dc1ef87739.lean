-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers.IsCover
end Lax956329.PermutationCovers.IsCover

namespace Lax956329.PermutationCovers

structure Matchings {D : Type} (B : SimpleGraph D) (O : Type) where
  move : D → D → Equiv.Perm O
  reverse : ∀ {a b}, B.Adj a b → move b a = (move a b).symm

def graph {D O : Type} {B : SimpleGraph D} (M : Matchings B O) : SimpleGraph (D × O) where
  Adj x y := B.Adj x.1 y.1 ∧ M.move x.1 y.1 x.2 = y.2
  symm := ⟨fun _ _ ⟨edge,eq⟩ => ⟨edge.symm, by rw [M.reverse edge,← eq,Equiv.symm_apply_apply]⟩⟩
  loopless := ⟨fun _ h => h.1.ne rfl⟩

end Lax956329.PermutationCovers
end

-- Lax956329.SheetPrefixes
section
namespace Lax956329
end Lax956329

namespace Lax956329.SheetPrefixes
end Lax956329.SheetPrefixes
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

end Lax956329.SupportSequence
end

-- Lax956329.CoverPass
section
namespace Lax956329.CoverPass

open PermutationCovers SheetPrefixes Instances

/-- The three possible neighborhoods along the subdivided base. The order is used
only on identity edges whose far prefix must be updated before the near one. -/
def Ordered {V : Type} {G : SimpleGraph V} {r : ℕ} (M : Matchings G (Fin r)) (phase : V → ℕ) : Prop :=
  ∀ a, ((G.neighborSet a).ncard ≤ 4 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _ ∧ phase b < phase a) ∨
    ((G.neighborSet a).ncard ≤ 2 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _) ∨
    (∃ c d, (∀ b, G.Adj a b → b = c ∨ b = d) ∧ phase c < phase a ∧ M.move a c = Equiv.refl _ ∧
      (M.move a d = Equiv.refl _ ∨ ∃ i j, M.move a d = Equiv.swap i j))

/-- A numbered matching presentation of the upper graph over a supplied lower sequence. -/
structure Presentation where
  upper : Graph
  base : Instance
  sheets : ℕ
  positive : 0 < sheets
  M : Matchings base.graph (Fin sheets)
  phase : Fin base.n → ℕ
  phaseBound : ∀ a, phase a ≤ 2
  ordered : Ordered M phase
  lift : upper.graph →g PermutationCovers.graph M
  inj : Function.Injective lift
  small : ∀ i ≤ base.sequence.stepCount, ∀ A ∈ base.sequence.partition i,
    SupportSequence.degree base.graph (base.sequence.partition i) A ≤ 4

/-- Upper adjacency, sheet count, and one unary array each for projection,
sheet rank and phase, followed by the numbered lower instance. -/
noncomputable def Presentation.bits (D : Presentation) : Lax434930.PolynomialTime.Word :=
  D.upper.bits ++ (numeral D.sheets ++
    ((List.ofFn fun x => numeral (D.lift x).1.val).flatten ++
    ((List.ofFn fun x => numeral (D.lift x).2.val).flatten ++
    ((List.ofFn fun x => numeral (D.phase (D.lift x).1)).flatten ++ D.base.bits))))

axiom sequence : ∃ g : Lax434930.PolynomialTime.Word → Lax434930.PolynomialTime.Word, Poly g ∧
    ∀ D : Presentation, ∃ S : Lax228581.TwinWidth.PartitionSequence D.upper.graph 4,
      (∀ j ≤ S.stepCount, ∀ A ∈ S.partition j, SupportSequence.degree D.upper.graph (S.partition j) A ≤ 4) ∧
      g D.bits = (⟨D.upper,S,D.base.k,D.base.positive⟩ : Instance).bits

end Lax956329.CoverPass
end

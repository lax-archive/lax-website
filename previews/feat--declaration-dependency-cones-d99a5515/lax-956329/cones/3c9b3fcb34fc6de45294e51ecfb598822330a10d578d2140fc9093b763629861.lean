-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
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

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat

namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeList {α : Type} (encode : α → Word) : List α → Word
  | [] => [false]
  | a :: as => true :: (encode a ++ encodeList encode as)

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

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability
end Lax429075.Satisfiability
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

abbrev Poly (f : Word → Word) := Nonempty (Turing.TM2ComputableInPolyTime id id f)

abbrev numeral := Lax429075.Encoding.encodeNat

noncomputable def matrix (n : ℕ) (R : Fin n → Fin n → Prop) : Word := by
  classical
  exact (List.ofFn fun i => List.ofFn fun j => decide (R i j)).flatten

noncomputable def Graph.bits (H : Graph) : Word :=
  numeral H.n ++ matrix H.n H.graph.Adj

end Lax956329.Instances
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Owner (m : ℕ) := Fin m × Fin m

abbrev Label := Fin 8

abbrev Port := Fin 20

def Congruent {m : ℕ} (d : ℕ) (x y : Owner m) : Prop :=
  x.1.val % d = y.1.val % d ∧ x.2.val % d = y.2.val % d

structure System (b : ℕ) where
  m : ℕ
  positive : 0 < m
  radices : List ℕ
  product_eq : radices.prod = m
  branching : ∀ r ∈ radices, 1 ≤ r ∧ r * r ≤ b
  move : Port → Equiv.Perm (Owner m)
  preserves : ∀ i j x y, Congruent (radices.take j).prod (move i x) (move i y) ↔
    Congruent (radices.take j).prod x y
  accept : Port → Owner m → Label → Label → Bool
  reverse : Equiv.Perm Port
  involution : ∀ i, reverse (reverse i) = i
  inverse_move : ∀ i, move (reverse i) = (move i).symm
  reverse_test : ∀ i x c d, accept (reverse i) (move i x) d c = accept i x c d

variable {b : ℕ}

def System.order (S : System b) := S.m * S.m

/-- The explicit radix list, reverse-port table, endpoint coordinates and truth tables. -/
def System.bits (S : System b) : Word :=
  numeral S.m ++ Lax429075.Encoding.encodeList numeral S.radices ++
    (List.finRange 20).flatMap fun i => numeral (S.reverse i).val ++
      (List.finRange S.m).flatMap fun x => (List.finRange S.m).flatMap fun y =>
        let v := (x, y)
        let w := S.move i v
        numeral w.1.val ++ numeral w.2.val ++
          (List.finRange 8).flatMap fun c => (List.finRange 8).map fun d => S.accept i v c d

end Lax956329.Hierarchy
end

-- Lax956329.ConflictGraph
section
namespace Lax956329.ConflictGraph

open Hierarchy

variable {b : ℕ} (S : System b)

abbrev Vertex := {p : Owner S.m × Label // ∀ i, S.move i p.1 = p.1 →
  S.accept i p.1 p.2 p.2 = true}

def rejects (u v : Vertex S) : Prop :=
  ∃ i, S.move i u.val.1 = v.val.1 ∧ S.accept i u.val.1 u.val.2 v.val.2 = false

def graph : SimpleGraph (Vertex S) :=
  SimpleGraph.fromRel fun u v => u.val.1 = v.val.1 ∨ rejects S u v

end Lax956329.ConflictGraph
end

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

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision.forward
end Lax956329.Subdivision.forward

namespace Lax956329.Subdivision

open Instances

abbrev Edge (K : Graph) := {p : Fin K.n × Fin K.n // p.1 < p.2 ∧ K.graph.Adj p.1 p.2}

end Lax956329.Subdivision
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence
end Lax956329.SupportSequence
end

-- Lax956329.CoverTowers
section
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

noncomputable def Tower.bits {b : ℕ} {base top : Graph} : Tower b base top → Word
  | .root => false :: base.bits
  | .step (upper := upper) t c => true :: (t.bits ++ upper.bits ++ numeral c.sheets ++
      (List.finRange upper.n).flatMap fun i => numeral (c.proj i).val)

structure Piece (b : ℕ) (base : Graph) where
  top : Graph
  tower : Tower b base top
  K : Graph
  inclusion : K.graph →g top.graph
  injective : Function.Injective inclusion

noncomputable def Piece.bits {b : ℕ} {base : Graph} (Q : Piece b base) (k : ℕ) : Word :=
  numeral k ++ Q.tower.bits ++ Q.K.bits ++
    (List.finRange Q.K.n).flatMap fun i => numeral (Q.inclusion i).val

end Lax956329.CoverTowers
end

-- Lax956329.PortPaths
section
namespace Lax956329.PortPaths

variable {V : Type}

abbrev Position (h : ℕ) := Fin (2 * h + 1)

def graph (J : SimpleGraph V) (h : ℕ) (port : V → V → Fin (h + 1)) :
    SimpleGraph (V × Position h) :=
  SimpleGraph.fromRel fun u v =>
    (u.1 = v.1 ∧ u.2.val + 1 = v.2.val) ∨
    (J.Adj u.1 v.1 ∧ u.2.val = 2 * (port u.1 v.1).val ∧ v.2.val = 2 * (port v.1 u.1).val)

end Lax956329.PortPaths
end

-- Lax956329.PortConstruction
section
namespace Lax956329.PortConstruction

open Instances Hierarchy CoverTowers Lax434930.PolynomialTime

/-- A path has $h+1$ ports and $2h+1$ vertices. -/
abbrev h : ℕ := 326

noncomputable def threshold {b : ℕ} (S : System b) (K : Graph) (l : ℕ) : ℕ :=
  l * Nat.card (Subdivision.Edge K) + h * Nat.card (ConflictGraph.Vertex S) + S.order

/-- The port assignment, its subgraph embedding, and the binary output of the
construction all refer to the same graph $K$. -/
axiom layout (b : ℕ) : ∃ base : Graph, DegreeLE base.graph 3 ∧
    ∀ l : ℕ, ∃ f : Word → Word, Poly f ∧ ∀ S : System b,
      ∃ (Q : Piece b base) (port : ConflictGraph.Vertex S → ConflictGraph.Vertex S → Fin (h + 1)),
        f S.bits = Q.bits (threshold S Q.K l) ∧
        Nonempty (Q.K.graph ≃g PortPaths.graph (ConflictGraph.graph S) h port)

end Lax956329.PortConstruction
end

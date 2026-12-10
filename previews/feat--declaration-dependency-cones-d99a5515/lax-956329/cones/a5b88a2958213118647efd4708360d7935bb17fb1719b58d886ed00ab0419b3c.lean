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
namespace Lax956329.Subdivision
end Lax956329.Subdivision

namespace Lax956329.Subdivision.forward
end Lax956329.Subdivision.forward
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence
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

/-- The template is independent of the input. Each level projects the two
owner coordinates to their preceding residue classes. -/
axiom embedding (b : ℕ) : ∃ base : Graph, DegreeLE base.graph 3 ∧ ∀ S : System b,
    ∃ (Q : Piece b base) (port : ConflictGraph.Vertex S → ConflictGraph.Vertex S → Fin (h+1)),
      Nonempty (Q.K.graph ≃g PortPaths.graph (ConflictGraph.graph S) h port)

end Lax956329.PortConstruction
end

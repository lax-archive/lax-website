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

end Lax956329.Hierarchy
end

-- Lax956329.ConflictGraph
section
namespace Lax956329.ConflictGraph

open Hierarchy

variable {b : ℕ} (S : System b)

abbrev Vertex := {p : Owner S.m × Label // ∀ i, S.move i p.1 = p.1 →
  S.accept i p.1 p.2 p.2 = true}

end Lax956329.ConflictGraph
end

-- Lax956329.PermutationCovers
section
namespace Lax956329
end Lax956329

namespace Lax956329.PermutationCovers
end Lax956329.PermutationCovers

namespace Lax956329.PermutationCovers.IsCover
end Lax956329.PermutationCovers.IsCover

namespace Lax956329.PermutationCovers.Matchings
end Lax956329.PermutationCovers.Matchings

namespace Lax956329.PermutationCovers.graph
end Lax956329.PermutationCovers.graph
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
end Lax956329.CoverTowers

namespace Lax956329.CoverTowers.Cover
end Lax956329.CoverTowers.Cover

namespace Lax956329.CoverTowers.Piece
end Lax956329.CoverTowers.Piece

namespace Lax956329.CoverTowers.Tower
end Lax956329.CoverTowers.Tower

namespace Lax956329.CoverTowers.Tower.bits
end Lax956329.CoverTowers.Tower.bits

namespace Lax956329.CoverTowers.Tower.root
end Lax956329.CoverTowers.Tower.root

namespace Lax956329.CoverTowers.Tower.step
end Lax956329.CoverTowers.Tower.step
end

-- Lax956329.PortPaths
section
namespace Lax956329.PortPaths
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

end Lax956329.PortConstruction
end

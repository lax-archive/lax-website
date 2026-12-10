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
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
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

/-- A subgraph of the top inherits every degree bound of the base. -/
axiom degree {base : Graph} {b d : ℕ} (h : DegreeLE base.graph d) (Q : Piece b base) :
    DegreeLE Q.K.graph d

end Lax956329.CoverTowers
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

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
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances

namespace Lax956329.Instances.Graph
end Lax956329.Instances.Graph

namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy.System
end Lax956329.Hierarchy.System

namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Label := Fin 8

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit

open Hierarchy

abbrev Pos := Fin 22

abbrev Vector := Pos → Bool

abbrev Gate := Vector × Pos

def readBit (v : Label) := decide (v.val%2 = 1)

def flag (v : Label) := decide (v.val/2%2 = 1)

def nextPos (j : Pos) : Pos := ⟨(j.val+1)%22,Nat.mod_lt _ (by decide)⟩

def compareBit (u : Label) (x : Bool) : Bool := decide (readBit u=x)

def chain (verdict : Vector → Bool) (m : Vector) (j : Pos) (u v : Label) : Bool :=
  let next := flag u || decide (readBit u ≠ m j)
  decide ((j.val=0 → flag u=false) ∧
    (j.val+1<22 → flag v=next) ∧ (j.val+1=22 → verdict m=true ∨ next=true))

axiom realization (verdict : Vector → Bool) (x : Vector) :
    (∃ h : Gate → Label, ∀ m j, compareBit (h (m,j)) (x j) = true ∧
      chain verdict m j (h (m,j)) (h (m,nextPos j)) = true) ↔ verdict x = true

end Lax956329.QueryCircuit
end

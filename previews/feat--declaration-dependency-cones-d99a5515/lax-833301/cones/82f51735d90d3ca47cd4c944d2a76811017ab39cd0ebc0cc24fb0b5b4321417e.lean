-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

-- Lax833301.Schedules
section
namespace Lax833301.Schedules.Template.Good
end Lax833301.Schedules.Template.Good

namespace Lax833301.Schedules

abbrev Kind := Fin 7

structure Template where
  Fixed : Type
  Probe : Type
  Blocker : Type
  [fixedFinite : Fintype Fixed]
  [probeFinite : Fintype Probe]
  [blockerFinite : Fintype Blocker]
  entry : Fixed
  exit : Fixed
  collector : Fixed
  opening : Blocker → Fixed
  closing : Blocker → Fixed
  color : Blocker → Kind
  test : Probe → Kind
  arc : Fixed ⊕ Probe → Fixed ⊕ Probe → Prop

attribute [instance] Template.fixedFinite Template.probeFinite Template.blockerFinite

end Lax833301.Schedules
end

-- Lax183560.PathDecomposition
section
namespace Lax183560
end Lax183560

namespace Lax183560.PathDecomposition
end Lax183560.PathDecomposition

namespace Lax183560.PathDecomposition.PathDecomposition
end Lax183560.PathDecomposition.PathDecomposition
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

-- Lax833301.Instances
section
namespace Lax833301
end Lax833301

namespace Lax833301.Instances
end Lax833301.Instances

namespace Lax833301.Instances.Input
end Lax833301.Instances.Input
end

-- Lax833301.ThreePartition
section
namespace Lax833301.ThreePartition

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax429075.Encoding Instances

structure Instance where
  m : ℕ
  b : ℕ
  nonempty : 0 < m
  size : Fin (3*m) → ℕ
  small : ∀ i, 2 * size i < b
  large : ∀ i, b < 4 * size i
  total : ∑ i, size i = m * b

end Lax833301.ThreePartition
end

-- Lax833301.Tracks
section
namespace Lax833301.Tracks.Label
end Lax833301.Tracks.Label

namespace Lax833301.Tracks.endpoint
end Lax833301.Tracks.endpoint

namespace Lax833301.Tracks.fixedLabel
end Lax833301.Tracks.fixedLabel

namespace Lax833301.Tracks.precedes
end Lax833301.Tracks.precedes

namespace Lax833301.Tracks.probeLabel
end Lax833301.Tracks.probeLabel

namespace Lax833301.Tracks.Label.bit
end Lax833301.Tracks.Label.bit

namespace Lax833301.Tracks.Label.boundary
end Lax833301.Tracks.Label.boundary

namespace Lax833301.Tracks.Label.collector
end Lax833301.Tracks.Label.collector

namespace Lax833301.Tracks.Label.entry
end Lax833301.Tracks.Label.entry

namespace Lax833301.Tracks.Label.exit
end Lax833301.Tracks.Label.exit

namespace Lax833301.Tracks.Label.gate
end Lax833301.Tracks.Label.gate

namespace Lax833301.Tracks.Label.item
end Lax833301.Tracks.Label.item

namespace Lax833301.Tracks.Label.letter
end Lax833301.Tracks.Label.letter

namespace Lax833301.Tracks.Label.name
end Lax833301.Tracks.Label.name

namespace Lax833301.Tracks.Label.slot
end Lax833301.Tracks.Label.slot

namespace Lax833301.Tracks.Label.stage
end Lax833301.Tracks.Label.stage

namespace Lax833301.Tracks

open Schedules ThreePartition

abbrev items (I : Instance) := 3*I.m

def nameLength (I : Instance) := Nat.clog 2 (items I)

abbrev stages (I : Instance) := items I * nameLength I

abbrev slots (I : Instance) := 2*I.m*I.b

abbrev Blocker (I : Instance) := Fin (items I) ⊕ (Fin (stages I + 1) × Fin 4) ⊕ Fin (slots I)

abbrev Fixed (I : Instance) := Fin 4 ⊕ (Fin (stages I) × Bool) ⊕ (Blocker I × Bool)

end Lax833301.Tracks
end

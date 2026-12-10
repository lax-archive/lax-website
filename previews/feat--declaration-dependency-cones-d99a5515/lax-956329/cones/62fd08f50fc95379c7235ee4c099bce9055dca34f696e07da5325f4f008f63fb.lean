-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.Hamming
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax956329.EqualityTests
section
namespace Lax956329.EqualityTests

variable {V C : Type} [Fintype V] [DecidableEq C] {d : ℕ}

def boundary [DecidableEq V] (move : Fin d → Equiv.Perm V) (S : Finset V) : ℕ :=
  ∑ i, (S.filter fun x => move i x ∉ S).card

end Lax956329.EqualityTests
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

abbrev Owner (m : ℕ) := Fin m × Fin m

abbrev Port := Fin 20

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit
end Lax956329.QueryCircuit
end

-- Lax956329.TesterDistance
section
namespace Lax956329
end Lax956329

namespace Lax956329.TesterDistance
end Lax956329.TesterDistance
end

-- Lax956329.UniversalTester
section
namespace Lax956329.UniversalTester.Site.read
end Lax956329.UniversalTester.Site.read

namespace Lax956329.UniversalTester

abbrev Bit := ZMod 2

abbrev Rel (a : ℕ) := Fin a → Fin a → Bool

inductive Site (I V : Type)
  | left : I → Site I V
  | right : I → Site I V
  | relation : I → Site I V
  | aux : V → Site I V

structure Gadget (a : ℕ) where
  Index : Type
  Private : Type
  Coin : Type
  indices : Fintype Index
  privateIndices : Fintype Private
  coins : Fintype Coin
  positive : Nonempty Coin
  query : Coin → Fin 22 → Site Index Private
  verdict : Coin → (Fin 22 → Bit) → Bool
  code : Fin a → Index → Bit
  decode : (Index → Bit) → Fin a
  relation : Rel a → Index → Bit

attribute [instance] Gadget.indices Gadget.privateIndices Gadget.coins Gadget.positive

end Lax956329.UniversalTester
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification
end Lax956329.Amplification

namespace Lax956329.Amplification.Schedule
end Lax956329.Amplification.Schedule
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound
end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout
end Lax956329.OccurrenceLayout

namespace Lax956329.OccurrenceLayout.Pattern
end Lax956329.OccurrenceLayout.Pattern

namespace Lax956329.OccurrenceLayout.number
end Lax956329.OccurrenceLayout.number

namespace Lax956329.OccurrenceLayout.walk
end Lax956329.OccurrenceLayout.walk
end

-- Lax956329.WalkPower
section
namespace Lax956329.WalkPower
end Lax956329.WalkPower
end

-- Lax956329.TestComposition
section
namespace Lax956329.TestComposition

open Hierarchy OccurrenceLayout

structure Network where
  Var : Type
  Edge : Type
  vars : Fintype Var
  edges : Fintype Edge
  positive : Nonempty Edge
  var : Edge → Bool → Var
  route : Edge → Bool → List Port

attribute [instance] Network.vars Network.edges Network.positive

end Lax956329.TestComposition
end

-- Lax956329.OccurrenceReduction
section
namespace Lax956329.OccurrenceReduction

open Hierarchy Amplification EqualityTests TestComposition

abbrev Moves := (n : ℕ) → Fin 4 → Equiv.Perm (Owner n)

def Expands (M : Moves) (B : ℕ) : Prop := ∀ n (V : Finset (Owner n)), 2*V.card ≤ n*n →
    V.card ≤ B*boundary (M n) V

end Lax956329.OccurrenceReduction
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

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

variable {b : ℕ}

end Lax956329.Hierarchy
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
namespace Lax956329.OccurrenceLayout.Pattern
end Lax956329.OccurrenceLayout.Pattern

namespace Lax956329.OccurrenceLayout.walk
end Lax956329.OccurrenceLayout.walk

namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

/-- A low coordinate gives the occurrence type, and the high coordinate gives its owner. -/
def number (s m : ℕ) : Owner s × Owner m ≃ Owner (s*m) :=
  let c : Fin m × Fin s ≃ Fin (s*m) := finProdFinEquiv.trans (finCongr (Nat.mul_comm m s))
  { toFun := fun (a,u) => (c (u.1,a.1),c (u.2,a.2))
    invFun := fun z => (((c.symm z.1).2,(c.symm z.2).2),((c.symm z.1).1,(c.symm z.2).1))
    left_inv := by rintro ⟨⟨a,b⟩,⟨u,v⟩⟩; simp
    right_inv := by rintro ⟨u,v⟩; simp }

end Lax956329.OccurrenceLayout
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Order.Ring.Rat
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Lattice.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.NNRat.BigOperators
import Mathlib.Data.NNRat.Defs
import Mathlib.Logic.Relation

-- Lax434175.Kernels
section
namespace Lax434175
end Lax434175

namespace Lax434175.Kernels
end Lax434175.Kernels
end

-- Lax434175.Modules
section
namespace Lax434175.Modules
end Lax434175.Modules
end

-- Lax434175.Problems
section
namespace Lax434175
end Lax434175

namespace Lax434175.Problems
end Lax434175.Problems
end

-- Lax434175.Assembly
section
namespace Lax434175.Assembly
end Lax434175.Assembly
end

-- Lax434175.Batching
section
namespace Lax434175.Batching

open Lax434175.Kernels Lax434175.Modules

inductive Mode
  | serial
  | parallel

inductive Capacity
  | unbounded
  | bounded
  | sizes

end Lax434175.Batching
end

-- Lax434175.Objectives
section
namespace Lax434175.Objectives

open Lax434175.Kernels Lax434175.Modules

inductive Value
  | makespan
  | lmax
  | sumC
  | sumWC
  | sumT
  | sumWT
  | sumU
  | sumWU
  | sumZ
  | sumWZ
  | sumF
  | sumWF
  | fmax
  | maxWF
  | sumWTCommon
  | sumWUWindow (k : ℕ)
  deriving DecidableEq

/-- How the cost is formed from the completion times. -/
inductive Kind
  | maximum
  | tardiness
  | late
  | notJustInTime
  | flow
  | maximumFlow
  deriving DecidableEq

def kind : Value → Kind
  | .makespan | .lmax => .maximum
  | .sumC | .sumWC | .sumT | .sumWT | .sumWTCommon => .tardiness
  | .sumU | .sumWU | .sumWUWindow _ => .late
  | .sumZ | .sumWZ => .notJustInTime
  | .sumF | .sumWF => .flow
  | .fmax | .maxWF => .maximumFlow

end Lax434175.Objectives
end

-- Lax434175.Operations
section
namespace Lax434175.Operations
end Lax434175.Operations
end

-- Lax434175.OperationsFamily
section
namespace Lax434175.OperationsFamily
end Lax434175.OperationsFamily
end

-- Lax434175.TimeReversal
section
namespace Lax434175.TimeReversal
end Lax434175.TimeReversal
end

-- Lax434175.PreemptionUseless
section
namespace Lax434175.PreemptionUseless
end Lax434175.PreemptionUseless
end

-- Lax434175.BatchingZeroSetup
section
namespace Lax434175.BatchingZeroSetup

open Lax434175.Problems Lax434175.Assembly

open Lax434175 Lax434175.Operations Lax434175.OperationsFamily Lax434175.TimeReversal

open Lax434175.PreemptionUseless

/-- The objective does not decrease when a completion time grows: every
objective except the just-in-time ones. -/
def isRegular (o : Objectives.Value) : Bool :=
  Objectives.kind o != .notJustInTime

/-- The capacities a single-machine problem is read in: at most one job per
batch in either mode, and unbounded capacity in serial mode for a regular
objective. -/
def capacityAllowed : Batching.Mode → Batching.Capacity → Objectives.Value → Bool
  | _, .bounded, _ => true
  | .serial, .unbounded, o => isRegular o
  | _, _, _ => false

end Lax434175.BatchingZeroSetup
end

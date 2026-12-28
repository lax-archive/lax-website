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

-- Lax434175.ParallelMachines
section
namespace Lax434175.ParallelMachines
end Lax434175.ParallelMachines
end

-- Lax434175.Preemptive
section
namespace Lax434175.Preemptive
end Lax434175.Preemptive
end

-- Lax434175.Interruption
section
namespace Lax434175.Interruption

open Lax434175.Kernels Lax434175.Modules Lax434175.ParallelMachines Lax434175.Preemptive

inductive Mode
  | none
  | restarts
  | pmtn
  /-- Preemption without migration: all pieces of a job, or of an operation,
  occupy the same set of machines. -/
  | pmtnNoMigration
  deriving DecidableEq

end Lax434175.Interruption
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

def isNoneMode : Interruption.Mode → Bool
  | .none => true
  | _ => false

end Lax434175.BatchingZeroSetup
end

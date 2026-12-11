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

-- Lax434175.Counts
section
namespace Lax434175.Counts

open Lax434175.Kernels Lax434175.Modules

inductive Bound
  | atMost (k : ℕ)
  | constant
  | unlimited
  | atMostJobsPlusOne
  | any

end Lax434175.Counts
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

open Lax434175.Problems Lax434175.Assembly

open Lax434175 Lax434175.Operations Lax434175.OperationsFamily Lax434175.TimeReversal

def atMostOne : Counts.Bound → Bool
  | .atMost 0 | .atMost 1 => true
  | _ => false

end Lax434175.PreemptionUseless
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic
end Lax977378.Logic
end

-- Lax977378.OuterContexts
section
namespace Lax977378.OuterContexts
end Lax977378.OuterContexts
end

-- Lax977378.Blocks
section
namespace Lax977378.Blocks
end Lax977378.Blocks
end

-- Lax977378.Stage
section
namespace Lax977378.Stage
end Lax977378.Stage
end

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety

open Lax977378.Logic Lax977378.OuterContexts

def radius : Nat → Nat
  | 0 => 0
  | i+1 => radius i + (i+1)

end Lax977378.TagSafety
end

-- Lax977378.SourceRun
section
namespace Lax977378.SourceRun

open Lax977378.Logic Lax977378.OuterContexts Lax977378.Blocks Lax977378.Stage Lax977378.TagSafety

def limit (d : Nat) (N : Nat → Nat) (b : Nat) : Nat → Nat
  | 0 => b
  | j+1 => (3*(d+1)^(radius (j+1)) + N j) * limit d N b j

end Lax977378.SourceRun
end

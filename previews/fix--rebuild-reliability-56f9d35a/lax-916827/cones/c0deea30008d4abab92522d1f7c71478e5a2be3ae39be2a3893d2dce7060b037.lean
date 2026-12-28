-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Finite.Basic

-- Lax916827.TwoWayTransducers
section
namespace Lax916827.TwoWayTransducers
end Lax916827.TwoWayTransducers
end

-- Lax916827.ConfigurationGraphs
section
namespace Lax916827.ConfigurationGraphs

open Lax916827.TwoWayTransducers

namespace TwoWay

variable {A B Q : Type}

/-- The letter to the left of the gap `j` of `w`, if any. -/
def prevAt (w : List A) (j : ℕ) : Option A := if j = 0 then none else w[j - 1]?

variable {L : Type}

end TwoWay

end Lax916827.ConfigurationGraphs
end

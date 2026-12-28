-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Paths
import Mathlib.Data.Finset.Sym

-- Lax17.Paths
section
namespace Lax17.Paths
end Lax17.Paths
end

-- Lax17.Crossbar
section
namespace Lax17.Crossbar

universe u

open Lax17.Paths

/-- The parameter is an integral power of two. -/
def IsPowerOfTwo (g : ℕ) : Prop :=
  ∃ exponent : ℕ, g = 2 ^ exponent

end Lax17.Crossbar
end

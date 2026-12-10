-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Multiset.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax119563.ColoredGraphs
section
namespace Lax119563
end Lax119563

namespace Lax119563.ColoredGraphs
end Lax119563.ColoredGraphs

namespace Lax119563.ColoredGraphs.ColoredGraph
end Lax119563.ColoredGraphs.ColoredGraph
end

-- Lax119563.WeisfeilerLeman
section
namespace Lax119563.WeisfeilerLeman.color
end Lax119563.WeisfeilerLeman.color

open Lax119563.ColoredGraphs

namespace Lax119563.WeisfeilerLeman

/-- The atomic type of a `k`-tuple: which entries are equal, which entries are adjacent,
and the colors of the entries. -/
structure AtomicType (k : ℕ) where
  eq : Fin k → Fin k → Bool
  adj : Fin k → Fin k → Bool
  color : Fin k → ℕ

/-- The colors used by `k`-WL in round `r`. -/
def Color (k : ℕ) : ℕ → Type
  | 0 => AtomicType k
  | r + 1 => Color k r × Multiset (Fin k → Color k r)

end Lax119563.WeisfeilerLeman
end

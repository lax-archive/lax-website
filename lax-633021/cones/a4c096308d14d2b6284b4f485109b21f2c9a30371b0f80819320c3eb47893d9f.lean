-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Rat.Floor

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021.WeightedIndependentSet

/-- A vertex set in an explicitly specified finite ambient set. -/
abbrev Solution := (n : ℕ) × Finset (Fin n)

end Lax633021.WeightedIndependentSet
end

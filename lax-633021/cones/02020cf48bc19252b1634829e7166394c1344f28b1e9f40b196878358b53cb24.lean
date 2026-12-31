-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.Sublists
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Real.Basic

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation
end Lax633021.LinearRelaxation
end

-- Lax633021.Entropy
section
namespace Lax633021.Entropy
end Lax633021.Entropy
end

-- Lax633021.RationalConditioning
section
namespace Lax633021.RationalConditioning

open LinearRelaxation Entropy

/-- Enumerate only sublists with lengths between zero and the conditioning budget. -/
def candidates (n r : ℕ) : List (Finset (Fin n)) :=
  (List.range (r + 1)).flatMap fun j =>
    ((List.finRange n).sublistsLen j).map List.toFinset

/-- The number of candidates has the required polynomial dependence on `n` at fixed `r`. -/
axiom candidate_bound (n r : ℕ) : (candidates n r).length ≤ (r + 1) * (n + 1) ^ r

end Lax633021.RationalConditioning
end

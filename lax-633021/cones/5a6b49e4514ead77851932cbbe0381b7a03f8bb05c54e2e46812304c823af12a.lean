-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation
end Lax633021.LinearRelaxation
end

-- Lax633021.SeparatorComponents
section
namespace Lax633021.SeparatorComponents

/-- The recursive answer is the union of the answers on the parts. -/
def combine {n : ℕ} {ι : Type} [Fintype ι] (I : ι → Finset (Fin n)) :
    Finset (Fin n) := Finset.univ.biUnion I

end Lax633021.SeparatorComponents
end

-- Lax633021.ComponentCutEncoding
section
namespace Lax633021.ComponentCutEncoding
end Lax633021.ComponentCutEncoding
end

-- Lax633021.ComputedRounding
section
namespace Lax633021.ComputedRounding

open SeparatorComponents (combine)

inductive Result (n : ℕ)
  | found (vertices : Finset (Fin n))
  | cut (vertices : Finset (Fin n)) (bound : ℕ)

open LinearRelaxation SeparatorComponents

open ComponentCutEncoding

end Lax633021.ComputedRounding
end

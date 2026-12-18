-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic

-- Lax902677.Labels
section
namespace Lax902677.Labels
end Lax902677.Labels
end

-- Lax902677.Skeleton
section
namespace Lax902677.Skeleton

open Labels Finset

open scoped Classical

noncomputable section

variable {n : ℕ}

def core (G : SimpleGraph (Fin n)) : Set (Fin n) :=
  {v | ¬ (G.neighborSet v).Subsingleton}

end

end Lax902677.Skeleton
end

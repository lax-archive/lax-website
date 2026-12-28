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

def δ : ℝ := 1 / 10 ^ (9 : ℕ)

variable {n : ℕ}

end

end Lax902677.Skeleton
end

-- Lax902677.Spread
section
namespace Lax902677.Spread

open Labels Skeleton

noncomputable section

def scale (n : ℕ) : ℝ := (n : ℝ) ^ (δ / 100)

end

end Lax902677.Spread
end

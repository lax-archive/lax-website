-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic

-- Lax191628.Geometry
section
namespace Lax191628.Geometry
end Lax191628.Geometry
end

-- Lax191628.Scale
section
namespace Lax191628.Scale

open Geometry

/-- Natural logarithm of the side length at k = 2^j. -/
noncomputable def logSide (j : ℕ) :=
  ((2:ℝ)^j + 512 * (2:ℝ)^j * j) * Real.log 2 + 2 * (2^j - (1:ℝ)) * Real.log 100

end Lax191628.Scale
end

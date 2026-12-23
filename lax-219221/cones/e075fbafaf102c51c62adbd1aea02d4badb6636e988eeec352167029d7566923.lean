-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Topology.Algebra.InfiniteSum.Real

-- Lax219221.TwoLineSums
section
namespace Lax219221.TwoLineSums

/-- The function `ω`. -/
noncomputable def omega (s s' : ℝ) : ℝ := (3 * max s s' - min s s') / max s s' ^ 2

end Lax219221.TwoLineSums
end

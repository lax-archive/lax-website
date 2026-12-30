-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Real.Basic

-- Lax641446.GapEstimates
section
namespace Lax641446.GapEstimates

axiom completeness_ratio {N z T : ℝ} (hN : 0 < N)
    (hz : (1 : ℝ) / 40000 ≤ z) (hz' : (1 : ℝ) / 40000 ≤ 1 - z)
    (hT : T ≤ 22) : T / (N ^ 2 * (z * (1 - z))) < 10 ^ 12 / N ^ 2

end Lax641446.GapEstimates
end

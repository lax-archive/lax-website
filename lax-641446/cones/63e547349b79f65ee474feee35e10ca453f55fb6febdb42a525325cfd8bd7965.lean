-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Real.Basic

-- Lax641446.GapEstimates
section
namespace Lax641446.GapEstimates

axiom soundness_contradiction {κ z ν T L D : ℝ}
    (hκ : 0 < κ) (hz₀ : 0 < z) (hz₁ : z < 1) (hν : 0 ≤ ν) (hL : 0 ≤ L)
    (hsmall : T ≤ κ * (z * (1 - z)))
    (htether : 2 * κ * L ≤ T) (htransfer : z * (1 - z) ≤ 36 * ν + L)
    (hraw : D ≤ T) (hgap : 0 < ν → 100 * κ * ν < D) : False

end Lax641446.GapEstimates
end

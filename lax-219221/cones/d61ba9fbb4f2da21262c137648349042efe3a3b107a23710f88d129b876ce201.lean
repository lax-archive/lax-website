-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.Algebra.InfiniteSum.Real

-- Lax219221.Constants
section
namespace Lax219221.Constants

open Real

/-- `p = 3 / π²`. -/
noncomputable def p : ℝ := 3 / π ^ 2

/-- The sum `β` of `2^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def beta : ℝ :=
  ∑' k : ℕ, (1 / 2 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The sum `γ` of `4^(-⌊log₂ z⌋) / z²` over the odd numbers `z = 2 k + 3 ≥ 3`. -/
noncomputable def gamma : ℝ :=
  ∑' k : ℕ, (1 / 4 : ℝ) ^ Nat.log 2 (2 * k + 3) / ((2 * k + 3 : ℕ) : ℝ) ^ 2

/-- The constant `c_3`. -/
noncomputable def c3 : ℝ := 5 / 3 + (2 + √3) / 27 - p * (259 / 648 + 32 / 9 * beta)

/-- The constant `c_6`. -/
noncomputable def c6 : ℝ :=
  1 / 4 + (2 + √3) / 54 - p * (260869 / 793800 + 32 / 9 * beta - 16 / 3 * gamma)

/-- The constant `c_4`. -/
noncomputable def c4 : ℝ := 2 * c3 + c6 - 3 / 2

/-- The constant `c_5`. -/
noncomputable def c5 : ℝ := c3 + 2 * c6 - 1

/-- The constants `c_k` for `k = 3, 4, 5, 6`. -/
noncomputable def c : ℕ → ℝ
  | 3 => c3
  | 4 => c4
  | 5 => c5
  | 6 => c6
  | _ => 0

end Lax219221.Constants
end

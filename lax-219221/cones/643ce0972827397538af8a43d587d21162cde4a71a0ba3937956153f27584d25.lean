-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.InfiniteSum.Real

-- Lax219221.Signatures
section
namespace Lax219221.Signatures
end Lax219221.Signatures
end

-- Lax219221.Averages
section
namespace Lax219221.Averages
end Lax219221.Averages
end

-- Lax219221.Constants
section
namespace Lax219221.Constants
end Lax219221.Constants
end

-- Lax219221.TwoLineSums
section
namespace Lax219221.TwoLineSums
end Lax219221.TwoLineSums
end

-- Lax219221.ConstantSums
section
namespace Lax219221.ConstantSums

open Lax219221.Signatures Lax219221.Averages Lax219221.TwoLineSums Lax219221.Constants Polynomial

/-- The constants `λ_k`: `1/24, 1/8, 1/8, 1/24` for `k = 3, 4, 5, 6`. -/
noncomputable def lam (k : ℕ) : ℝ := (Nat.choose 3 (k - 3) : ℝ) / 24

end Lax219221.ConstantSums
end

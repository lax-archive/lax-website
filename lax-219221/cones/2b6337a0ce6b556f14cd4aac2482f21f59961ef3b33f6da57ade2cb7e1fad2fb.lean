-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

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

-- Lax219221.PowersOfTwo
section
namespace Lax219221.PowersOfTwo

open Lax219221.Signatures Lax219221.Averages Finset Polynomial

/-- The polynomial `B_μ(q)`. Its coefficients are the numbers of open-down caps with `0`, `1`, `2` and
`3` elements in an interval of `2^μ` consecutive integers. -/
noncomputable def B (μ : ℕ) : ℚ[X] :=
  1 + C ((2 : ℚ) ^ μ) * X + C ((2 : ℚ) ^ (μ + 1) - μ - 2) * X ^ 2 +
    C ((2 : ℚ) ^ μ - μ - 1) * X ^ 3

end Lax219221.PowersOfTwo
end

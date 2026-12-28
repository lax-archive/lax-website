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

-- Lax219221.OneLineHoles
section
namespace Lax219221.OneLineHoles
end Lax219221.OneLineHoles
end

-- Lax219221.Averages
section
namespace Lax219221.Averages

open Lax219221.Signatures Lax219221.OneLineHoles Finset Polynomial

/-- `f` has the average `m` over all `x < 2^R` and `n < 2^S`, for all large `R`, `S`. -/
def Mean₂ (f : ℕ → ℕ → ℚ[X]) (m : ℚ[X]) : Prop :=
  ∃ R₀, ∀ R ≥ R₀, ∀ S ≥ R₀,
    ∑ x ∈ range (2 ^ R), ∑ n ∈ range (2 ^ S), f x n = C (2 ^ R * 2 ^ S : ℚ) * m

end Lax219221.Averages
end

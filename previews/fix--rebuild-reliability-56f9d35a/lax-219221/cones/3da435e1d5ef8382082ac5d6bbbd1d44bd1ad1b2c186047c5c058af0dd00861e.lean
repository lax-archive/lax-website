-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

-- Lax219221.Signatures
section
namespace Lax219221.Signatures
end Lax219221.Signatures
end

-- Lax219221.Position
section
namespace Lax219221.Position

open Lax219221.Signatures

/-- For `i < k < j`: the point `(k, f k)` lies below the line through `(i, f i)` and `(j, f j)`. -/
def RBelow (f : ℤ → ℝ) (i k j : ℤ) : Prop :=
  f k * ((j : ℝ) - i) < f i * ((j : ℝ) - k) + f j * ((k : ℝ) - i)

end Lax219221.Position
end

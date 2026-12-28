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

/-- A signature: signs `τ_l(i)` with `τ_l(i + 2^l) = -τ_l(i)`. -/
structure Signature where
  /-- The sign `τ_l(i)`. -/
  s : ℕ → ℤ → ℤ
  /-- The values are `1` and `-1`. -/
  sign : ∀ l i, s l i = 1 ∨ s l i = -1
  /-- The values at `i` and `i + 2^l` have different signs. -/
  anti : ∀ l i, s l (i + 2 ^ l) = -s l i

namespace Signature

variable (τ : Signature)

end Signature

/-- The three types of functions: `F_τ`, `F'_τ` (here `G`) and `H_τ`. -/
inductive Kind
  /-- The type `F`: the levels are merged in the pairs `(0,1), (2,3), …` -/
  | F
  /-- The type `F'`: level `0` is alone, and the pairs are `(1,2), (3,4), …` -/
  | G
  /-- The type `H`: no levels are merged. -/
  | H
  deriving DecidableEq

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

/-- The polynomial `B_μ` or `B_{μ-1}` which occurs in the formula for `t = 2^s` and the type `K`. -/
noncomputable def Bmod (K : Kind) (s μ : ℕ) : ℚ[X] :=
  if 2 ≤ μ ∧ ((K = .F ∧ μ % 2 = (s - 1) % 2) ∨ (K = .G ∧ μ % 2 = s % 2)) then B (μ - 1) else B μ

end Lax219221.PowersOfTwo
end

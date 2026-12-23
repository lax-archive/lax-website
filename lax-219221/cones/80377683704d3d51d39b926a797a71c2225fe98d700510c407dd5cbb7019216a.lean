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

/-- The coefficient of `δ^n` in the function of the given type. -/
def coeff (τ : Signature) : Kind → ℕ → ℤ → ℤ
  | .F, n, i => 2 * τ.s (2 * n) i + τ.s (2 * n + 1) i
  | .G, 0, i => τ.s 0 i
  | .G, n + 1, i => 2 * τ.s (2 * n + 1) i + τ.s (2 * n + 2) i
  | .H, n, i => τ.s n i

/-- The function `F_τ`, `F'_τ` or `H_τ` with the parameter `δ`. -/
noncomputable def fn (K : Kind) (τ : Signature) (δ : ℝ) (i : ℤ) : ℝ :=
  ∑' n, δ ^ n * (coeff τ K n i : ℝ)

end Lax219221.Signatures
end

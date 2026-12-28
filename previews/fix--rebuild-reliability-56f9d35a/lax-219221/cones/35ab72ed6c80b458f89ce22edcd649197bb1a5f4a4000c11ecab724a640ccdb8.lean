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

/-- `τ_l` has the period `2^(l+1)`. -/
theorem period (l : ℕ) (i : ℤ) : τ.s l (i + 2 ^ (l + 1)) = τ.s l i := by
  have h : i + 2 ^ (l + 1) = i + 2 ^ l + 2 ^ l := by rw [pow_succ]; ring
  rw [h, τ.anti, τ.anti, neg_neg]

/-- A multiple of `2^(l+1)` does not change the sign `τ_l`. -/
theorem even_mul (l : ℕ) (i n : ℤ) : τ.s l (i + 2 ^ (l + 1) * n) = τ.s l i := by
  induction n using Int.induction_on with
  | zero => simp
  | succ n ih =>
    rw [← ih, ← τ.period l (i + 2 ^ (l + 1) * n)]; congr 1; ring
  | pred n ih =>
    rw [← ih, ← τ.period l (i + 2 ^ (l + 1) * (-n - 1))]; congr 1; ring

/-- An odd multiple of `2^l` changes the sign `τ_l`. -/
theorem odd_mul (l : ℕ) (i n : ℤ) : τ.s l (i + 2 ^ l * (2 * n + 1)) = -τ.s l i := by
  have h : i + 2 ^ l * (2 * n + 1) = i + 2 ^ l + 2 ^ (l + 1) * n := by rw [pow_succ]; ring
  rw [h, τ.even_mul, τ.anti]

/-- The signature `τ^{x,a}`, where `a = 2^r (2 n + 1)`: its signs are `τ_{r+l}(x + i a)`. -/
def restrict (x : ℤ) (r : ℕ) (n : ℤ) : Signature where
  s l i := τ.s (r + l) (x + i * (2 ^ r * (2 * n + 1)))
  sign l i := τ.sign _ _
  anti l i := by
    have h : x + (i + 2 ^ l) * (2 ^ r * (2 * n + 1))
        = x + i * (2 ^ r * (2 * n + 1)) + 2 ^ (r + l) * (2 * n + 1) := by
      rw [pow_add]; ring
    rw [h, τ.odd_mul]

end Signature

end Lax219221.Signatures
end

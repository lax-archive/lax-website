-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Topology.Algebra.InfiniteSum.Real

-- Lax219221.TwoLineSums
section
namespace Lax219221.TwoLineSums

/-- The function `ω`. -/
noncomputable def omega (s s' : ℝ) : ℝ := (3 * max s s' - min s s') / max s s' ^ 2

/-- The term of `Σ_{r,r'}`, `r, r' ≥ 2`, which belongs to the spans `2^e` and `2^e'`. -/
noncomputable def term (x : ℕ × ℕ) : ℝ :=
  (1 / 2) ^ x.1 * (1 / 2) ^ x.2 * omega (2 ^ x.1) (2 ^ x.2)

/-- `Σ_{r,r'}`: `r` and `r'` are the numbers of vertices on the two lines. -/
noncomputable def Sg : ℕ → ℕ → ℝ
  | 1, 2 => ∑' e : ℕ, (1 / 2 : ℝ) ^ e * omega 0 (2 ^ e)
  | 1, 3 => ∑' e : ℕ, (1 / 2 : ℝ) ^ (e + 1) * omega 0 (2 ^ (e + 1))
  | 2, 2 => ∑' x, term x
  | 2, 3 => ∑' x : ℕ × ℕ, term (x.1 + 1, x.2)
  | 3, 3 => ∑' x : ℕ × ℕ, term (x.1 + 1, x.2 + 1)
  | _, _ => 0

/-- The constants `κ_k`. -/
noncomputable def kappa : ℕ → ℝ
  | 3 => 2 * Sg 1 2 - 4
  | 4 => 2 * Sg 1 3 + Sg 2 2 - 1
  | 5 => 2 * Sg 2 3
  | 6 => Sg 3 3
  | _ => 0

/-- The values of the constants `κ_k`. -/
axiom kappa_eq : kappa 3 = 4 ∧ kappa 4 = 257 / 49 ∧ kappa 5 = 136 / 49 ∧ kappa 6 = 26 / 49

end Lax219221.TwoLineSums
end

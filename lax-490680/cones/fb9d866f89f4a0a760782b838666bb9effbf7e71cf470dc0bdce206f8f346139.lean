-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Data.Nat.Find

-- Lax490680.Scale
section
namespace Lax490680.Scale

theorem root_exists (E v y : ℕ) :
    ∃ n : ℕ, y^E * v^10 ≤ n^(E+1) := by
  let n := y^E * v^10 + 1
  have pos : 1 ≤ n := Nat.succ_pos _
  refine ⟨n,(Nat.le_succ _).trans ?_⟩
  simpa only [pow_one] using Nat.pow_le_pow_right pos (show 1 ≤ E+1 by omega)

/-- Ceiling of the (E+1)-st root of y^E v^10. -/
noncomputable def debt (E v y : ℕ) : ℕ := Nat.find (root_exists E v y)

noncomputable def loss (D E v y : ℕ) : ℕ :=
  min (y-v) (min (debt E v y) (v^(D+16)))

end Lax490680.Scale
end

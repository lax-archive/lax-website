-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Data.Nat.Find

-- Lax490680.Scale
section
namespace Lax490680.Scale

structure Growth (B C D E : ℕ) : Prop where
  pos : 1 ≤ B
  high : 1000000*(B+1) ≤ C
  tall : 128*(B+1)*(E+1)+2 ≤ D
  short : D ≤ C
  slow : ∀ a b : ℕ, (20*B)*a+a ≤ (20*B)*b → 2*C^20*a^E ≤ b^E

structure Large (B C D E v : ℕ) : Prop where
  pos : 10000000 ≤ v
  c : C^20 ≤ v
  exp : 4000*(E+1) ≤ v
  bc : 1000*B*C^2 ≤ v
  dc : D*C+2 ≤ v
  poly : (100000*(D+16))^2 ≤ v
  big : 1000000000*(B+1) ≤ v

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

def quota (B D v y : ℕ) := min (v^(2*(D+16))) (y/(10*B))

axiom step {B C D E v y : ℕ} (g : Growth B C D E) (q : Large B C D E v)
    (level : v^10 < y) :
    let τ := quota B D v y
    10*B*τ ≤ y ∧ 10000*v^2 ≤ τ ∧ v^4 ≤ τ ∧ τ ≤ 2^(v/10000) ∧
    ∀ z, y-τ ≤ z → z ≤ y-τ+1 →
      loss D E (C*v) z + 2000*v^2 ≤ loss D E v y + τ/v^4

end Lax490680.Scale
end

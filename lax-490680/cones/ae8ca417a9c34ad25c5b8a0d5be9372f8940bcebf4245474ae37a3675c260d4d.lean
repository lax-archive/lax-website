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

end Lax490680.Scale
end

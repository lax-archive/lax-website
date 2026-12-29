-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Data.Nat.Find

-- Lax490680.Scale
section
namespace Lax490680.Scale

structure Large (B C D E v : ℕ) : Prop where
  pos : 10000000 ≤ v
  c : C^20 ≤ v
  exp : 4000*(E+1) ≤ v
  bc : 1000*B*C^2 ≤ v
  dc : D*C+2 ≤ v
  poly : (100000*(D+16))^2 ≤ v
  big : 1000000000*(B+1) ≤ v

end Lax490680.Scale
end

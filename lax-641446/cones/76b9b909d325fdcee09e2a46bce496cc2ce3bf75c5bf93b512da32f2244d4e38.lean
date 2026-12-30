-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.Separable
import Mathlib.RingTheory.PowerSeries.Expand

-- Lax641446.TowerSeries
section
namespace Lax641446.TowerSeries

open scoped Classical BigOperators

noncomputable section

variable {K : Type} [Field K]

def term (r : ℕ) (large : 1<r) (b : PowerSeries K) (β : K) (n : ℕ) : K :=
  if _zero : n=0 then β else b.coeff n + if r∣n then (term r large b β (n/r))^r else 0
termination_by n
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero _zero) large

def lift (r : ℕ) (large : 1<r) (b : PowerSeries K) (β : K) : PowerSeries K :=
  PowerSeries.mk (term r large b β)

end

end Lax641446.TowerSeries
end

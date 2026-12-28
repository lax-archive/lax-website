-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Logic.Equiv.Basic

-- Lax238815.SwappedOrder
section
namespace Lax238815.SwappedOrder

open Classical in
/-- `⪯^{ab}`: the order `⪯` with `a` and `b` swapped. -/
noncomputable def swapped {A : Type} (le : A → A → Prop) (a b : A) : A → A → Prop :=
  fun c d => le (Equiv.swap a b c) (Equiv.swap a b d)

end Lax238815.SwappedOrder
end

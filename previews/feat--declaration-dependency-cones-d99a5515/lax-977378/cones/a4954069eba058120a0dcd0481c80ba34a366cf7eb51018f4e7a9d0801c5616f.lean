-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Threshold
section
namespace Lax977378.Threshold

def rareTotal (t : Nat) (counts : List Nat) : Nat :=
  ((counts.filter (fun n => decide (n < t))).sum)

end Lax977378.Threshold
end

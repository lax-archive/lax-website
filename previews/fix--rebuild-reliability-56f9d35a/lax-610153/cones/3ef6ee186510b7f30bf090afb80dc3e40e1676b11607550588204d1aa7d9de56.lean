-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Nat.Log

-- Lax610153.RandomMate
section
namespace Lax610153.RandomMate

structure Pair (β : Type) where
  left : β
  right : β
  leftEnd : Bool
  rightEnd : Bool
  distinct : left ≠ right

variable {β : Type}

def hit (p : Pair β) (f : β → Bool) : Prop :=
  f p.left = p.leftEnd ∧ f p.right = p.rightEnd

end Lax610153.RandomMate
end

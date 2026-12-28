-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Order.FixedPoints

-- Lax369799.FixedPointElimination
section
namespace Lax369799.FixedPointElimination

variable {α β : Type} [CompleteLattice α] [CompleteLattice β]

def firstMap (F : α × β →o α × β) (s : α →o β) : α →o α where
  toFun := fun a => (F (a, s a)).1
  monotone' := fun _ _ h => (F.monotone ⟨h, s.monotone h⟩).1

end Lax369799.FixedPointElimination
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Order.FixedPoints

-- Lax369799.FixedPointElimination
section
namespace Lax369799.FixedPointElimination

variable {α β : Type} [CompleteLattice α] [CompleteLattice β]

def sectionMap (F : α × β →o α × β) (a : α) : β →o β where
  toFun := fun b => (F (a, b)).2
  monotone' := fun b c h => (F.monotone (show (a, b) ≤ (a, c) from ⟨le_rfl, h⟩)).2

def greatestSection (F : α × β →o α × β) : α →o β where
  toFun := fun a => (sectionMap F a).gfp
  monotone' := fun a b h => OrderHom.gfp.monotone
    (fun c => (F.monotone (show (a, c) ≤ (b, c) from ⟨h, le_rfl⟩)).2)

end Lax369799.FixedPointElimination
end

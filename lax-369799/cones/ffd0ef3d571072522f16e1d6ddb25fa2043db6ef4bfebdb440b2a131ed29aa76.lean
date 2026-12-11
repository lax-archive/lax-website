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

def firstMap (F : α × β →o α × β) (s : α →o β) : α →o α where
  toFun := fun a => (F (a, s a)).1
  monotone' := fun _ _ h => (F.monotone ⟨h, s.monotone h⟩).1

axiom greatest (F : α × β →o α × β) :
    F.gfp = ((firstMap F (greatestSection F)).gfp,
      greatestSection F (firstMap F (greatestSection F)).gfp)

end Lax369799.FixedPointElimination
end

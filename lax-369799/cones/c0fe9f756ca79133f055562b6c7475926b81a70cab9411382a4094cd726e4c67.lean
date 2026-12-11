-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Order.FixedPoints

-- Lax369799.FixedPointRetraction
section
namespace Lax369799.FixedPointRetraction

variable {α β : Type} [CompleteLattice α] [CompleteLattice β]

def reduced (F : α →o α) (p : α →o β) (l : β →o α) : β →o β := p.comp (F.comp l)

axiom greatest (F : α →o α) (p : α →o β) (l : β →o α)
    (hp : ∀ x, p (l x) = x) (hF : ∀ x, l (p (F x)) = F x) :
    p F.gfp = (reduced F p l).gfp

end Lax369799.FixedPointRetraction
end

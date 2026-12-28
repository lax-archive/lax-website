-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic

-- Lax610153.LinkGraph
section
namespace Lax610153.LinkGraph

def linkGraph {α β : Type} (W : Finset α) (L : Finset β) (f g : β → α) :
    SimpleGraph ↥W where
  Adj x y := x ≠ y ∧ ∃ e ∈ L, (f e = x.val ∧ g e = y.val) ∨ (f e = y.val ∧ g e = x.val)
  symm := ⟨by
    rintro x y ⟨ne,e,h,he⟩
    exact ⟨ne.symm,e,h,he.symm⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax610153.LinkGraph
end

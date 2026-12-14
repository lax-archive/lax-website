-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators

-- Lax552819.ListRounding
section
namespace Lax552819.ListRounding

noncomputable def score {E I J : Type} [Fintype E] (win : E → I → J → Prop) (i : I) (j : J) : ℕ := by
  classical exact (Finset.univ.filter fun e => win e i j).card

axiom round {E I J : Type} [Fintype E] [Fintype I] [Fintype J] [Nonempty I] [Nonempty J]
    (win : E → I → J → Prop) (h : ∀ e, ∃ i j, win e i j) :
    ∃ i j, Fintype.card E ≤ Fintype.card I * Fintype.card J * score win i j

end Lax552819.ListRounding
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Defs
import Mathlib.Order.Monotone.Basic

-- Lax369799.InfiniteRamsey
section
namespace Lax369799.InfiniteRamsey

axiom pairs {C : Type} [Finite C] (color : ℕ → ℕ → C) :
    ∃ (f : ℕ → ℕ) (c : C), StrictMono f ∧ ∀ i j, i < j → color (f i) (f j) = c

end Lax369799.InfiniteRamsey
end

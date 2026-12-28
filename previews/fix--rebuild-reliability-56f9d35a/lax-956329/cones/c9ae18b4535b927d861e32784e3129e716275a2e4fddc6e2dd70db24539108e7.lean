-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card

-- Lax956329.EqualityTests
section
namespace Lax956329.EqualityTests

variable {V C : Type} [Fintype V] [DecidableEq C] {d : ℕ}

def failures (move : Fin d → Equiv.Perm V) (color : V → C) : ℕ :=
  ∑ i, (Finset.univ.filter fun x => color x ≠ color (move i x)).card

end Lax956329.EqualityTests
end

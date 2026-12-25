-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax238815.BoundedTiling
section
namespace Lax238815.BoundedTiling

variable {C : Type}

/-- The word `c` is the initial condition of length `|c|` of `t`: the bottom
row of `t` starts with `c`. -/
def Initial (t : ℕ → ℕ → C) (c : List C) : Prop :=
  ∀ (i : ℕ) (h : i < c.length), t i 0 = c[i]

end Lax238815.BoundedTiling
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.GroupTheory.Perm.Basic

-- Lax528502.ColoringGadgets
section
namespace Lax528502.ColoringGadgets

/-- Two consecutive positions in a clique of size k, numbered from 0. -/
structure Consecutive (k : ℕ) where
  left : Fin k
  right : Fin k
  next : right.val = left.val + 1

inductive Operation (k : ℕ)
  | copy
  | swap (i : Consecutive k)
  | choice (i : Consecutive k)

variable {k : ℕ}

end Lax528502.ColoringGadgets
end

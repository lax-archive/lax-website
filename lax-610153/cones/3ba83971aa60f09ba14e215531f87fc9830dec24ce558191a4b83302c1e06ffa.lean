-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic

-- Lax610153.ScaleCuts
section
namespace Lax610153.ScaleCuts

def weighted (d x : List ℕ) : ℕ := (List.zipWith (· * ·) d x).sum

/-- Row exceptions, free segments hitting group boundaries, and
exceptions at chosen prefixes. No row cost is paid at the frame. -/
def loss (K : ℕ) (q d p : List ℕ) (boundary : ℕ) : ℕ :=
  4 * q.tail.sum + boundary + K * weighted d p

end Lax610153.ScaleCuts
end

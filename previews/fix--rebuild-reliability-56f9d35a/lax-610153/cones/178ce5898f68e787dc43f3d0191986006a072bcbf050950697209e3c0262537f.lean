-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic

-- Lax610153.ScaleCuts
section
namespace Lax610153.ScaleCuts

def weighted (d x : List ℕ) : ℕ := (List.zipWith (· * ·) d x).sum

end Lax610153.ScaleCuts
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic

-- Lax610153.ScaleCuts
section
namespace Lax610153.ScaleCuts

/-- Each prefix uses L² marks. The memory counts earlier corners.
The next scale has at most two groups per row. -/
def Quotas (L K : ℕ) : ℕ → List ℕ → List ℕ → Prop
  | _, [_], [0] => True
  | a, q :: r :: qs, p :: ps =>
    L^2 * p ≤ a + 2*r ∧ Quotas L K (a + 8*K^2*(2*q+p)) (r :: qs) ps
  | _, _, _ => False

end Lax610153.ScaleCuts
end

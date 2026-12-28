-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Archimedean.Real.Basic

-- Lax833301.Constants
section
namespace Lax833301.Constants

axiom fiber (D A : ℕ) (hD : 0 < D) : ∃ t l : ℕ,
  0 < t ∧ A ≤ t ∧ t^2 < 2^t ∧ D*t^2+3 < 2^t ∧ D*t^2+2 < 2^(l+1) ∧
  l < t ∧ D*t^2 < (2*D+1)*(t-l)^2

end Lax833301.Constants
end

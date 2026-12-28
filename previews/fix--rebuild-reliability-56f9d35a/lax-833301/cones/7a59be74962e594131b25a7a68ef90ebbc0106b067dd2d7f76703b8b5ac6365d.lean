-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Archimedean.Real.Basic

-- Lax833301.Constants
section
namespace Lax833301.Constants

axiom depth (c : ℝ) (hc : 1 ≤ c) : ∃ D : ℕ, 0 < D ∧ 12*c < D

end Lax833301.Constants
end

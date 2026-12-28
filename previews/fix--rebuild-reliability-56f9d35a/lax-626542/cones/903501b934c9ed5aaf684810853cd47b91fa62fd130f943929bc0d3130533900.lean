-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax626542.MicroBulkTransit
section
namespace Lax626542.MicroBulkTransit

open Real Filter Topology

noncomputable section

/-- Mean squared displacement about `y₀`, written through the first two moments. -/
def meanSqAbout (m s y₀ : ℝ) : ℝ := s - 2 * y₀ * m + y₀ ^ 2

/-- Squared mass of a closed bosonic string state on a circle. -/
def massSq (α' R : ℝ) (n w : ℤ) (N Ñ : ℕ) : ℝ :=
  ((n : ℝ) / R) ^ 2 + ((w : ℝ) * R / α') ^ 2 + 2 / α' * ((N : ℝ) + Ñ - 2)

end

end Lax626542.MicroBulkTransit
end

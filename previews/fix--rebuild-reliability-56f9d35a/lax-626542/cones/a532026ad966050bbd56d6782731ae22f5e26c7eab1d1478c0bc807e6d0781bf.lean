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

/-- The dyad return probability. -/
def R (p₀ p₁ E₀ E₁ ħ t : ℝ) : ℝ :=
  1 - 4 * p₀ * p₁ * Real.sin ((E₁ - E₀) * t / (2 * ħ)) ^ 2

end

end Lax626542.MicroBulkTransit
end

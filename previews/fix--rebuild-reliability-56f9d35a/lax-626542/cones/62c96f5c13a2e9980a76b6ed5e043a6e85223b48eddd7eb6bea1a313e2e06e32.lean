-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax626542.MicroBulkTransit
section
namespace Lax626542.MicroBulkTransit

open Real Filter Topology

noncomputable section

/-- A kernel is micro-controlled if the crossed extent is the floor itself, or
if the kernel tends to its local value as the extent grows. -/
def MicroControlled (K : ℝ → ℂ) (Kloc : ℂ) (ℓ L₀ : ℝ) : Prop :=
  L₀ = ℓ ∨ Tendsto K atTop (𝓝 Kloc)

end

end Lax626542.MicroBulkTransit
end

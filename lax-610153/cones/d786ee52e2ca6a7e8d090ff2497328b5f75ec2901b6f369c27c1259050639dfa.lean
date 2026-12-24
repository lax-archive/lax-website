-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Real.Basic
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.OrdConnectedComponent

-- Lax610153.ReturnComponents
section
namespace Lax610153.ReturnComponents

def component (h : ℝ ≃o ℝ) (z : ℝ) : Set ℝ :=
  {x | ∀ y ∈ Set.Icc (min z x) (max z x), h y ≠ y}

end Lax610153.ReturnComponents
end

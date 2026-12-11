-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Exp

-- Lax853056.FiniteTime
section
namespace Lax853056.FiniteTime

noncomputable section

def forceLipschitz : ℝ := 457

def growthFactor (dt : ℝ) : ℝ := 1 + (forceLipschitz + 1) * dt

end

end Lax853056.FiniteTime
end

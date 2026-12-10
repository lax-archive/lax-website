-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Real.Sqrt

-- Lax523824.SchrodingerRemainderBound
section
namespace Lax523824.SchrodingerRemainderBound

noncomputable section

def schrodingerEnergy (mass momentum : ℝ) : ℝ :=
  momentum ^ 2 / (2 * mass)

end

end Lax523824.SchrodingerRemainderBound
end

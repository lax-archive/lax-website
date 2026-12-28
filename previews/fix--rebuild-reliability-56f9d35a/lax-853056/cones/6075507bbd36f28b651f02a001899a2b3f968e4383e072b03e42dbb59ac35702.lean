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

def iterationError (dt E0 R : ℝ) (n : ℕ) : ℝ :=
  growthFactor dt ^ n * (E0 + (n : ℝ) * dt * R)

axiom iterationError_finite_time_bound (dt E0 R T : ℝ) (n : ℕ)
    (hdt : 0 ≤ dt) (hE0 : 0 ≤ E0) (hR : 0 ≤ R)
    (horizon : (n : ℝ) * dt ≤ T) :
    iterationError dt E0 R n ≤
      Real.exp ((forceLipschitz + 1) * T) * (E0 + T * R)

end

end Lax853056.FiniteTime
end

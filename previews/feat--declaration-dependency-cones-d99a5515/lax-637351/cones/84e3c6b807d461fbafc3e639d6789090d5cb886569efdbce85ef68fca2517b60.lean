-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.PNat.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions

-- Lax637351.Algorithm
section
namespace Lax637351.Algorithm.step
end Lax637351.Algorithm.step

namespace Lax637351.Algorithm

open scoped ENNReal Classical

noncomputable section

/-- A coin flip, `true` with probability $p$ for $0\le p\le1$.
Outside this interval it always returns `false`; all algorithm claims use valid probabilities. -/
def coin (p : ℝ) : PMF Bool :=
  if h : 0 ≤ p ∧ p ≤ 1 then
    PMF.ofFintype (fun b : Bool ↦ ENNReal.ofReal (if b then p else 1 - p))
      -- Lean checks this proof that the probabilities sum to one; readers can skip it.
      (by simp_all [← ENNReal.ofReal_add])
  else PMF.pure false

end

end Lax637351.Algorithm
end

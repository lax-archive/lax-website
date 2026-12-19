-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Data.Fintype.Pi

-- Lax983985.Marking
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Marking

variable {I : Type} [Fintype I]

structure Rates (h H : ℕ) (p η : ℝ) : Prop where
  pos : 0 < p
  cap : p ≤ 1
  degree : 0 < H
  rare : p*H ≤ 1/2
  budget : η ≤ 1/2
  active : 0 ≤ η
  penalty : 64*η*H^2 ≤ p
  total : ((H*2^(h+1) : ℕ):ℝ) * (2 * Real.exp (-(2^(h/2):ℝ)*p/(32*H))) ≤ η/2

end Lax983985.Marking

end
end

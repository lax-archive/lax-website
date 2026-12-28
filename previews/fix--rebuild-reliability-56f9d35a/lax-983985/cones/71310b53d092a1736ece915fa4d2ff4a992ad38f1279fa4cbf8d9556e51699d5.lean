-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Exp

-- Lax983985.Flow
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Flow

variable {V E : Type} [Fintype E]

def cut (s t : E → V) (J : E → ℝ) (f : V → ℝ) :=
  ∑ e, J e * (f (s e) - f (t e)) ^ 2

end Lax983985.Flow

end
end

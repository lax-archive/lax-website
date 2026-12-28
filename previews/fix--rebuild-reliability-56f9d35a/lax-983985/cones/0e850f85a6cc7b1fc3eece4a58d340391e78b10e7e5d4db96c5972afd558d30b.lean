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

def div (s t : E → V) (l : E → ℝ) (v : V) :=
  ∑ e, l e * ((if s e = v then 1 else 0) - (if t e = v then 1 else 0))

end Lax983985.Flow

end
end

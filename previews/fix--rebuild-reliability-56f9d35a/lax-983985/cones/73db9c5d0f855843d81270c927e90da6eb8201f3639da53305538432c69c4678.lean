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

def touching (b : I → Bool → ℕ) (k : ℕ) := univ.filter fun i => ∃ s, b i s = k

end Lax983985.Marking

end
end

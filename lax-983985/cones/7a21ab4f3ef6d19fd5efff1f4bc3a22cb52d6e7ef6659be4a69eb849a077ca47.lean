-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Hamiltonian
import Mathlib.Data.Real.Basic

-- Lax983985.Transfer
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Transfer

variable {X Y V : Type} [Fintype X] [Fintype Y] [Fintype V]

def load (p : X → V → ℝ) (v : V) := ∑ x, p x v

end Lax983985.Transfer

end
end

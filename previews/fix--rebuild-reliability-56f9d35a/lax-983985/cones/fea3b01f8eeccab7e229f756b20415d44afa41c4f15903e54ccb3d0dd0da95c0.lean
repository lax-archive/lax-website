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

def boundary (H : SimpleGraph V) (R : Finset V) : ℝ :=
  ∑ v ∈ Rᶜ, ((H.neighborSet v ∩ (R : Set V)).ncard : ℝ)

end Lax983985.Transfer

end
end

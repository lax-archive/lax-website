-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.FixedPaths
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.FixedPaths

def stretch {V : Type} (H : SimpleGraph V) (x y : V) :=
  (H.neighborSet x).ncard ≤ 1 ∧ (H.neighborSet y).ncard ≤ 1 ∧
  x ≠ y ∧ H.Reachable x y

end Lax983985.FixedPaths

end
end

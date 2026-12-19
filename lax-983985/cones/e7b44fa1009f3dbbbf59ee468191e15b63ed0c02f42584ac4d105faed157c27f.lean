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

axiom unique_end :
    ∀ (V : Type) [Fintype V] (G H : SimpleGraph V) (A B : Finset V),
      B ⊆ A → (∀ x, (G.neighborSet x).ncard =
        if x ∈ B then 1 else if x ∈ A then 2 else 0) →
      H ≤ G → ∀ x y z, stretch H x y → stretch H x z → y = z

end Lax983985.FixedPaths

end
end

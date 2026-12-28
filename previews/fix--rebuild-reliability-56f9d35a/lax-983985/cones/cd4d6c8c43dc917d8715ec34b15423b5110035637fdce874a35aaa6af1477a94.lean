-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Hamiltonian
import Mathlib.Combinatorics.SimpleGraph.Matching

-- Lax983985.TwoFactor
section
open SimpleGraph

namespace Lax983985.TwoFactor

axiom cycle_of_factor :
    ∀ (V : Type) [Fintype V] [DecidableEq V] (G H : SimpleGraph V),
      H ≤ G → (∀ x, (H.neighborSet x).ncard = 2) → H.Connected →
      ∃ (v : V) (p : G.Walk v v), p.IsHamiltonianCycle

end Lax983985.TwoFactor
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.Hamilton
section
open SimpleGraph

namespace Lax983985.Hamilton

universe u

axiom hamilton_cycles :
    ∃ d₀ : ℕ, ∀ (V : Type u) [Finite V] [DecidableEq V] (G : SimpleGraph V),
      G.Connected → (∀ x y : V, ∃ φ : G ≃g G, φ x = y) →
      (∀ v : V, d₀ ≤ (G.neighborSet v).ncard) →
      ∃ (v : V) (p : G.Walk v v), p.IsHamiltonianCycle

end Lax983985.Hamilton
end

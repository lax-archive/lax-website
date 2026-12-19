-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Connectivity.Subgraph
import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.Switching
section
namespace Lax983985.Switching
end Lax983985.Switching
end

-- Lax983985.Roots
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Roots

open Switching

variable {V : Type}

def need (U Q : Set V) (x : V) : ℕ :=
  if x ∈ U then 2 else if x ∈ Q then 1 else 0

structure Cover (K : SimpleGraph V) (U Q : Set V) where
  paths : SimpleGraph V
  allowed : paths ≤ K
  degree : ∀ x, (paths.neighborSet x).ncard = need U Q x
  escapes : ∀ x ∈ U, ∃ y ∈ Q, paths.Reachable x y

end Lax983985.Roots

end
end

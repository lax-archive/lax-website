-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Nodup

-- Lax983985.PathCover
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.PathCover

variable {V X C : Type}

def need (U Q : Set V) (x : V) : ℕ := if x ∈ U then 2 else if x ∈ Q then 1 else 0

structure Forest (G : SimpleGraph V) (U Q : Set V) where
  paths : SimpleGraph V
  sub : paths ≤ G
  degree : ∀ x, (paths.neighborSet x).ncard = need U Q x
  acyclic : paths.IsAcyclic

end Lax983985.PathCover

end
end

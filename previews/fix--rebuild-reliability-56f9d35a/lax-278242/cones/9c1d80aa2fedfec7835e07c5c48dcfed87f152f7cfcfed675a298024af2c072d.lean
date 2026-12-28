-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card

-- Lax278242.Graphs
section
namespace Lax278242.Graphs

variable {V : Type} (G : SimpleGraph V)

def DegreeAtMost (D : ℕ) : Prop :=
  ∀ x, {y | G.Adj x y}.ncard ≤ D

end Lax278242.Graphs
end

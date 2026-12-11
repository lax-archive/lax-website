-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Set.Card

-- Lax560391.CClosedGraphs
section
namespace Lax560391.CClosedGraphs

def IsCClosed {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (c : ℕ) : Prop :=
  ∀ u v : V, u ≠ v → ¬G.Adj u v →
    {w : V | G.Adj u w ∧ G.Adj v w}.ncard < c

end Lax560391.CClosedGraphs
end

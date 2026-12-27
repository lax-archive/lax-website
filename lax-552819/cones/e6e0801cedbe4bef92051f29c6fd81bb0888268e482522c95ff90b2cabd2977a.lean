-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Topology.UnitInterval

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings

variable {V : Type} {r : ℕ}

def Colorable (F : SimpleGraph V) (r : ℕ) : Prop :=
  ∃ a : V → Fin r, ∀ u v, F.Adj u v → a u ≠ a v

end Lax552819.LocalColorings
end

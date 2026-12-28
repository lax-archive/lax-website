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

/-- The endpoints choose the first new vertex in opposite orders. -/
structure Interpolation (S : Set V) (P : Finset (V → Fin r))
    (choice : (V → Fin r) → V → Fin r) (u v : V) where
  lists : unitInterval → Finset (V → Fin r)
  closed : ∀ a, IsClosed {t | a ∈ lists t}
  covers : ∀ t, ∀ a ∈ P, ∃ e ∈ lists t, S.EqOn a e
  left : ∀ a ∈ P, ∃ e ∈ lists 0, S.EqOn a e ∧ e u = choice a u
  right : ∀ a ∈ P, ∃ e ∈ lists 1, S.EqOn a e ∧ e v = choice a v

end Lax552819.LocalColorings
end

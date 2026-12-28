-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Set.Card
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings
end Lax552819.LocalColorings
end

-- Lax552819.SiteLabels
section
namespace Lax552819.SiteLabels

open LocalColorings

open scoped Classical

variable {V : Type} [Fintype V] {r : ℕ} (F : SimpleGraph V) (c : Fin r)

abbrev Color (V : Type) (r : ℕ) := V → Fin r

end Lax552819.SiteLabels
end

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

variable {V : Type} {r : ℕ}

def Proper (F : SimpleGraph V) (S : Set V) (a : V → Fin r) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, F.Adj u v → a u ≠ a v

end Lax552819.LocalColorings
end

-- Lax552819.SiteLabels
section
namespace Lax552819.SiteLabels

open LocalColorings

open scoped Classical

variable {V : Type} [Fintype V] {r : ℕ} (F : SimpleGraph V) (c : Fin r)

abbrev Color (V : Type) (r : ℕ) := V → Fin r

noncomputable def restrictTo (S : Set V) (a : Color V r) : Color V r :=
  fun v => if v ∈ S then a v else c

noncomputable def rows (S : Set V) : Finset (Color V r) :=
  Finset.univ.filter fun a => Proper F S a ∧ restrictTo c S a = a

abbrev Row (S : Set V) := ↥(rows F c S)

end Lax552819.SiteLabels
end

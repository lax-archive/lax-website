-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Topology.Constructions.SumProd

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

def Diagram.dual {d : ℕ} {V E : Type} (T : Diagram d V E) : SimpleGraph V where
  Adj u v := u ≠ v ∧ ∃ e b, (T.side e b).cell = u ∧ (T.side e (!b)).cell = v
  symm := by
    constructor
    rintro u v ⟨ne,e,b,hu,hv⟩
    exact ⟨ne.symm,e,!b,hv,by simpa using hu⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax919488.FacePairings
end

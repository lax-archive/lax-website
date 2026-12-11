-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Image

-- Lax3.ColoredGraphs
section
namespace Lax3.ColoredGraphs
end Lax3.ColoredGraphs
end

-- Lax3.DistFO
section
namespace Lax3.DistFO

open Lax3.ColoredGraphs

variable {L n : ℕ}

/-- The vertices `u` and `v` are within distance `d` *inside* `D`: some
walk from `u` to `v` has length at most `d` and stays in `D`. This is
the walk distance of the substructure induced on `D`, with the carrier
kept. -/
def WithinDistIn {V : Type*} (D : Set V) (G : SimpleGraph V) (d : ℕ) (u v : V) : Prop :=
  ∃ w : G.Walk u v, w.length ≤ d ∧ ∀ x ∈ w.support, x ∈ D

end Lax3.DistFO
end

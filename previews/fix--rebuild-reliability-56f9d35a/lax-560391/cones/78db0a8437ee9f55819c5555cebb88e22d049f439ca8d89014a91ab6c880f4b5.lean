-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Real.Basic
import Mathlib.Order.Lattice.Nat

-- Lax560391.IntervalRepresentation
section
namespace Lax560391.IntervalRepresentation

structure IntervalRepresentation {V : Type} (G : SimpleGraph V) where
  lo : V → ℝ
  hi : V → ℝ
  nonempty : ∀ v, lo v ≤ hi v
  represents : ∀ u v, u ≠ v →
    (G.Adj u v ↔ lo u ≤ hi v ∧ lo v ≤ hi u)

end Lax560391.IntervalRepresentation
end

-- Lax560391.IntervalGraphs
section
namespace Lax560391.IntervalGraphs

def IsInterval {V : Type} (G : SimpleGraph V) : Prop :=
  Nonempty (Lax560391.IntervalRepresentation.IntervalRepresentation G)

end Lax560391.IntervalGraphs
end

-- Lax560391.DistanceToInterval
section
namespace Lax560391.DistanceToInterval

open Lax560391.IntervalGraphs

noncomputable def distanceToInterval {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k : ℕ | ∃ S : Finset V, (S.card = k) ∧
    (IsInterval (G.induce {v | v ∉ S}))}

end Lax560391.DistanceToInterval
end

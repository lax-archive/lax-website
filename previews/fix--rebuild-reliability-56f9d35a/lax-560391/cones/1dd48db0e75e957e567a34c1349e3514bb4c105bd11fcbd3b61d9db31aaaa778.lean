-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Real.Basic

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

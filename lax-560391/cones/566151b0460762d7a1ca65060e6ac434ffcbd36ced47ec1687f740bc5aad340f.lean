-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Real.Basic

-- Lax560391.BoxRepresentation
section
namespace Lax560391.BoxRepresentation

structure BoxRepresentation {V : Type} (G : SimpleGraph V) (k : ℕ) where
  lo : V → Fin k → ℝ
  hi : V → Fin k → ℝ
  nonempty : ∀ v i, lo v i ≤ hi v i
  represents : ∀ u v, u ≠ v →
    (G.Adj u v ↔ ∀ i, lo u i ≤ hi v i ∧ lo v i ≤ hi u i)

end Lax560391.BoxRepresentation
end

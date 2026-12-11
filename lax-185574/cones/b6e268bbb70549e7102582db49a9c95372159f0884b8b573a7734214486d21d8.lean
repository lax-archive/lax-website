-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Order.Fin.Basic

-- Lax185574.AtomicMatching
section
namespace Lax185574.AtomicMatching

universe u

variable {V : Type u}

/-- The tuples `a` and `b` are atomically matched in `G`: adjacency of
`a i` and `b j` is described by `i = j`, by `i ≠ j`, or by `i ≥ j`. -/
def AtomicallyMatched (G : SimpleGraph V) {t : ℕ} (a b : Fin t → V) : Prop :=
  (∀ i j, G.Adj (a i) (b j) ↔ i = j) ∨
  (∀ i j, G.Adj (a i) (b j) ↔ i ≠ j) ∨
  (∀ i j, G.Adj (a i) (b j) ↔ j ≤ i)

end Lax185574.AtomicMatching
end

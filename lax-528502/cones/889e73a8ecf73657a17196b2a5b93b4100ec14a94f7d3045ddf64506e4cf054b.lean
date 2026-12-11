-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax528502.GraphProblems
section
namespace Lax528502.GraphProblems

/-- The set can be ordered as a path with no chords. -/
def InducesPath {n : ℕ} (G : SimpleGraph (Fin n)) (S : Finset (Fin n)) : Prop :=
  ∃ p : List (Fin n), p ≠ [] ∧ p.Nodup ∧ p.toFinset = S ∧
    ∀ i j : Fin p.length, G.Adj (p.get i) (p.get j) ↔ i.val + 1 = j.val ∨ j.val + 1 = i.val

end Lax528502.GraphProblems
end

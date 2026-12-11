-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax528502.GraphProblems
section
namespace Lax528502.GraphProblems

/-- Membership bits in vertex order. -/
def incidence {n : ℕ} (S : Finset (Fin n)) : List ℕ :=
  List.ofFn fun i => if i ∈ S then 1 else 0

end Lax528502.GraphProblems
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax158776.AdjacencyMatrix
section
namespace Lax158776.AdjacencyMatrix

/-- The input `n, A₀₀, A₀₁, …, A_{n-1,n-1}`, where `A_{uv}` is `1` if `u` and `v`
are adjacent in `G` and `0` otherwise. -/
def encode {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj] : List ℕ :=
  n :: (List.finRange n).flatMap fun u =>
    (List.finRange n).map fun v => if G.Adj u v then 1 else 0

end Lax158776.AdjacencyMatrix
end

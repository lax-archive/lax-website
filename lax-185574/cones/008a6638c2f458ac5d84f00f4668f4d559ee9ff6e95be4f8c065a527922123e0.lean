-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax185574.Graphs
section
namespace Lax185574.Graphs

/-- A graph on the vertices `0, 1, …, n - 1`. -/
structure Graph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The adjacency relation. -/
  Adj : Fin n → Fin n → Prop
  /-- Adjacency is symmetric. -/
  symm : ∀ u v, Adj u v → Adj v u
  /-- No vertex is adjacent to itself. -/
  loopless : ∀ v, ¬ Adj v v

/-- The mathlib `SimpleGraph` `H` on the vertices `0, 1, …, n - 1` as a
graph, with the same adjacency. -/
def Graph.ofSimpleGraph {n : ℕ} (H : SimpleGraph (Fin n)) : Graph :=
  ⟨n, H.Adj, fun _ _ h => H.adj_symm h, fun _ => H.irrefl⟩

end Lax185574.Graphs
end

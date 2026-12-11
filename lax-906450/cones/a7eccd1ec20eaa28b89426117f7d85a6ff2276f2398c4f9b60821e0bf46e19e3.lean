-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Tactic.DeriveFintype

-- Lax906450.StrongNemhauserTrotter
section
namespace Lax906450.StrongNemhauserTrotter

/-- The adjacency matrix of a numbered graph, preceded by its order. -/
def encodeGraph {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj] : List ℕ :=
  n :: (List.ofFn fun u => List.ofFn fun v => if G.Adj u v then 1 else 0).flatten

end Lax906450.StrongNemhauserTrotter
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Order.Lattice.Nat

-- Lax560391.DistanceHereditaryGraphs
section
namespace Lax560391.DistanceHereditaryGraphs

/-- Every connected induced subgraph retains the distances of `G`.
Extended distance avoids identifying disconnected pairs with distance zero. -/
def IsDistanceHereditary {V : Type} (G : SimpleGraph V) : Prop :=
  ∀ S : Set V, (G.induce S).Connected →
    ∀ u v : S, (G.induce S).edist u v = G.edist u.1 v.1

end Lax560391.DistanceHereditaryGraphs
end

-- Lax560391.DistanceToDistanceHereditary
section
namespace Lax560391.DistanceToDistanceHereditary

open Lax560391.DistanceHereditaryGraphs

noncomputable def distanceToDistanceHereditary
    {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k : ℕ | ∃ S : Finset V, (S.card = k) ∧
    (IsDistanceHereditary (G.induce {v | v ∉ S}))}

end Lax560391.DistanceToDistanceHereditary
end

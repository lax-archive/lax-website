-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Metric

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

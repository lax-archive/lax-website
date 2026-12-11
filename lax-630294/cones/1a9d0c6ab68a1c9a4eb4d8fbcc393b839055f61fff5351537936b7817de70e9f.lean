-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.Graph.Delete
import Mathlib.Combinatorics.Graph.Simple
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Set.Card

-- Lax630294.SpanningStructures
section
namespace Lax630294.SpanningStructures

open Graph

variable {α β : Type*}

/-- The simple graph underlying the spanning subgraph of `G` with edge set `F`. -/
abbrev underlying (G : Graph α β) (F : Set β) : SimpleGraph V(G) :=
  (G.restrict F).toSimpleGraph

/-- `F` is a spanning forest of `G` with exactly `k` components. -/
def IsSpanningForest (G : Graph α β) (F : Set β) (k : ℕ) : Prop :=
  F ⊆ E(G) ∧ (G.restrict F).Simple ∧ (underlying G F).IsAcyclic ∧
    ENat.card (underlying G F).ConnectedComponent = k

end Lax630294.SpanningStructures
end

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

/-- The vertices of `G` incident to an edge of `F`. -/
def incidentVertices (G : Graph α β) (F : Set β) : Set α :=
  {x | ∃ e ∈ F, G.Inc e x}

/-- `F` is a spanning forest of `G` with exactly `k` components. -/
def IsSpanningForest (G : Graph α β) (F : Set β) (k : ℕ) : Prop :=
  F ⊆ E(G) ∧ (G.restrict F).Simple ∧ (underlying G F).IsAcyclic ∧
    ENat.card (underlying G F).ConnectedComponent = k

end Lax630294.SpanningStructures
end

-- Lax630294.TGraph
section
namespace Lax630294.TGraph
end Lax630294.TGraph
end

-- Lax630294.MGraph
section
namespace Lax630294.MGraph

open Graph Lax630294.SpanningStructures Lax630294.TGraph

variable {α β : Type*}

/-- `F` is a spanning forest of `G` with four components, each containing a vertex
of the cycle `C`. -/
def IsFourComponentForestMeeting (G : Graph α β) (C F : Set β) : Prop :=
  IsSpanningForest G F 4 ∧
    ∀ x : V(G), ∃ c : V(G), (c : α) ∈ incidentVertices G C ∧ (underlying G F).Reachable x c

end Lax630294.MGraph
end

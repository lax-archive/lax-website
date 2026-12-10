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

/-- `T` is a spanning tree of `G`. -/
def IsSpanningTree (G : Graph α β) (T : Set β) : Prop :=
  T ⊆ E(G) ∧ (G.restrict T).Simple ∧ (underlying G T).IsTree

end Lax630294.SpanningStructures
end

-- Lax630294.TGraph
section
namespace Lax630294.TGraph

open Graph Lax630294.SpanningStructures

variable {α β : Type*}

/-- `T₁, T₂` are spanning trees of `G` sharing at most one edge. -/
def IsTWitness (G : Graph α β) (T₁ T₂ : Set β) : Prop :=
  IsSpanningTree G T₁ ∧ IsSpanningTree G T₂ ∧ (T₁ ∩ T₂).encard ≤ 1

/-- `G` is a `T`-graph: it has a `T`-witness. -/
def IsTGraph (G : Graph α β) : Prop :=
  ∃ T₁ T₂ : Set β, IsTWitness G T₁ T₂

end Lax630294.TGraph
end

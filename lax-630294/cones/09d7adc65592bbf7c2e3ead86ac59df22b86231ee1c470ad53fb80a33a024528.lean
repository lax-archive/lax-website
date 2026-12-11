-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.Graph.Basic
import Mathlib.Combinatorics.Graph.Delete
import Mathlib.Combinatorics.Graph.Simple
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ENat.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Fin.Basic
import Mathlib.Order.Monotone.Basic

-- Lax630294.Gossiping
section
namespace Lax630294.Gossiping

open Graph

variable {α β : Type*}

/-- A strict temporal path from `u` to `v` with respect to the labeling `ℓ`: a path
of some length `k` whose edge labels strictly increase along the path. -/
def HasTemporalPath (G : Graph α β) (ℓ : β → ℕ) (u v : α) : Prop :=
  ∃ (k : ℕ) (x : Fin (k + 1) → α) (e : Fin k → β),
    x 0 = u ∧ x (Fin.last k) = v ∧ Function.Injective x ∧
    (∀ i : Fin k, G.IsLink (e i) (x i.castSucc) (x i.succ)) ∧
    StrictMono (fun i => ℓ (e i))

/-- The labeling `ℓ` makes `G` temporally connected: every vertex reaches every
vertex by a strict temporal path. -/
def IsTemporallyConnected (G : Graph α β) (ℓ : β → ℕ) : Prop :=
  ∀ u ∈ V(G), ∀ v ∈ V(G), HasTemporalPath G ℓ u v

/-- `G` is label-connected, i.e. a yes-instance of Gossiping: some labeling makes it temporally connected. -/
def IsLabelConnected (G : Graph α β) : Prop :=
  ∃ ℓ : β → ℕ, IsTemporallyConnected G ℓ

end Lax630294.Gossiping
end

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

/-- `C` is the edge set of a cycle of `G` of some length `n ≥ 1`: there are
pairwise distinct vertices `v 0, …, v (n - 1)` and pairwise distinct edges
`e 0, …, e (n - 1)` such that `e i` links `v i` and `v (i + 1)`, with indices
taken modulo `n`, and `C` consists of these edges. Its length is `C.encard`. -/
def IsCycle (G : Graph α β) (C : Set β) : Prop :=
  ∃ n : ℕ, 0 < n ∧ ∃ (v : ZMod n → α) (e : ZMod n → β),
    Function.Injective v ∧ Function.Injective e ∧
    (∀ i, G.IsLink (e i) (v i) (v (i + 1))) ∧ Set.range e = C

/-- `T` is a spanning tree of `G`. -/
def IsSpanningTree (G : Graph α β) (T : Set β) : Prop :=
  T ⊆ E(G) ∧ (G.restrict T).Simple ∧ (underlying G T).IsTree

/-- `F` is a spanning forest of `G` with exactly `k` components. -/
def IsSpanningForest (G : Graph α β) (F : Set β) (k : ℕ) : Prop :=
  F ⊆ E(G) ∧ (G.restrict F).Simple ∧ (underlying G F).IsAcyclic ∧
    ENat.card (underlying G F).ConnectedComponent = k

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

/-- `C, F₁, F₂` is an `M`-witness of `G`. -/
def IsMWitness (G : Graph α β) (C F₁ F₂ : Set β) : Prop :=
  IsCycle G C ∧ 4 ≤ C.encard ∧
  IsFourComponentForestMeeting G C F₁ ∧ IsFourComponentForestMeeting G C F₂ ∧
  Disjoint C F₁ ∧ Disjoint C F₂ ∧ Disjoint F₁ F₂

/-- `G` admits an `M`-witness. -/
def AdmitsMWitness (G : Graph α β) : Prop :=
  ∃ C F₁ F₂ : Set β, IsMWitness G C F₁ F₂

/-- `G` is an `M`-graph: it admits an `M`-witness and is not a `T`-graph. -/
def IsMGraph (G : Graph α β) : Prop :=
  AdmitsMWitness G ∧ ¬ IsTGraph G

end Lax630294.MGraph
end

-- Lax630294.Characterization
section
namespace Lax630294.Characterization

open Graph Lax630294.Gossiping Lax630294.TGraph Lax630294.MGraph

universe u v

/-- A finite multigraph is label-connected if and only if it has at most one vertex,
is a `T`-graph, or is an `M`-graph. -/
axiom isLabelConnected_iff {α : Type u} {β : Type v} (G : Graph α β)
    (hV : V(G).Finite) (hE : E(G).Finite) :
    IsLabelConnected G ↔ V(G).Subsingleton ∨ IsTGraph G ∨ IsMGraph G

end Lax630294.Characterization
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.ModelTheory.Basic

-- Lax185574.BipartiteGraphs
section
namespace Lax185574.BipartiteGraphs

universe u w z

/-- The bipartite graph on `α ⊕ β` with an edge between `inl a` and
`inr b` exactly when `E a b`. -/
def bipartiteGraph {α : Type u} {β : Type w} (E : α → β → Prop) : SimpleGraph (α ⊕ β) :=
  SimpleGraph.fromRel fun s t => ∃ a b, s = .inl a ∧ t = .inr b ∧ E a b

variable {V : Type z}

end Lax185574.BipartiteGraphs
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.BipartiteFlip
section
namespace Lax185574.BipartiteFlip

open Lax185574.BipartiteGraphs Lax185574.GaifmanGraph

universe u w

/-- **Four-part flip of a bipartite graph.** For representatives `x`
and `y`, some flip of `E` on the four parts given by adjacency to `y`
and to `x` keeps only edges `uv` with `dist^B(u, v) ≤ 5` and
`dist^{B̄}(u, v) ≤ 5`. -/
axiom exists_flip_close {X : Type u} {Y : Type w} (E : X → Y → Prop) (x : X) (y : Y) :
    ∃ E' : X → Y → Prop,
      (∀ (u u' : X) (v v' : Y), (E u y ↔ E u' y) → (E x v ↔ E x v') →
        ((E' u v ↔ E u v) ↔ (E' u' v' ↔ E u' v'))) ∧
      ∀ (u : X) (v : Y), E' u v →
        WithinDist (bipartiteGraph E) 5 (.inl u) (.inr v) ∧
          WithinDist (bipartiteGraph fun a b => ¬ E a b) 5 (.inl u) (.inr v)

end Lax185574.BipartiteFlip
end

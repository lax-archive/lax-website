-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax185574.BipartiteGraphs
section
namespace Lax185574.BipartiteGraphs

universe u w z

/-- The bipartite graph on `α ⊕ β` with an edge between `inl a` and
`inr b` exactly when `E a b`. -/
def bipartiteGraph {α : Type u} {β : Type w} (E : α → β → Prop) : SimpleGraph (α ⊕ β) :=
  SimpleGraph.fromRel fun s t => ∃ a b, s = .inl a ∧ t = .inr b ∧ E a b

variable {V : Type z}

/-- `Ḡ[X, Y]`, on two copies of `V`: the left copy of `u ∈ X` and the
right copy of `v ∈ Y` are adjacent if `u = v` or `u` and `v` are
non-adjacent in `G`. -/
def coPairGraph (G : SimpleGraph V) (X Y : Set V) : SimpleGraph (V ⊕ V) :=
  bipartiteGraph fun u v => u ∈ X ∧ v ∈ Y ∧ (u = v ∨ ¬ G.Adj u v)

end Lax185574.BipartiteGraphs
end

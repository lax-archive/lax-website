-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.Partrec
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability
import Mathlib.Order.Fin.Basic

-- Lax185574.AtomicMatching
section
namespace Lax185574.AtomicMatching

universe u

variable {V : Type u}

/-- The tuples `a` and `b` are atomically matched in `G`: adjacency of
`a i` and `b j` is described by `i = j`, by `i ≠ j`, or by `i ≥ j`. -/
def AtomicallyMatched (G : SimpleGraph V) {t : ℕ} (a b : Fin t → V) : Prop :=
  (∀ i j, G.Adj (a i) (b j) ↔ i = j) ∨
  (∀ i j, G.Adj (a i) (b j) ↔ i ≠ j) ∨
  (∀ i j, G.Adj (a i) (b j) ↔ j ≤ i)

end Lax185574.AtomicMatching
end

-- Lax185574.FirstOrderTypes
section
namespace Lax185574.FirstOrderTypes

open FirstOrder FirstOrder.Language

universe u v w z

variable {L : Language.{u, v}}

/-- The quantifier rank of a formula: the nesting depth of its
quantifiers. -/
def quantifierRank {α : Type w} : {n : ℕ} → L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => max (quantifierRank φ) (quantifierRank ψ)
  | _, .all φ => quantifierRank φ + 1

variable {V : Type z}

section

variable [L.Structure V]

/-- The type `tp_q(v̄/W)` of quantifier rank `q` of the tuple `v` over
the parameter set `W`: the formulas of quantifier rank at most `q` with
parameters from `W` that hold of `v`. -/
def rankTypeOver (q : ℕ) (W : Set V) {k : ℕ} (v : Fin k → V) :
    Set (L.Formula (Fin k ⊕ W)) :=
  {φ | quantifierRank φ ≤ q ∧ φ.Realize (Sum.elim v Subtype.val)}

/-- `Types_{k,q}(X/Y)`: the types of quantifier rank `q` over `Y` of the
`k`-tuples from `X`. -/
def typesOver (k q : ℕ) (X Y : Set V) : Set (Set (L.Formula (Fin k ⊕ Y))) :=
  rankTypeOver q Y '' {v : Fin k → V | ∀ i, v i ∈ X}

end

/-- `|Types_{k,q}(X/Y)|`: the number of types of quantifier rank `q` over
`Y` realized by `k`-tuples from `X`, in the structure `M`. -/
noncomputable def typeCountOver (M : L.Structure V) (k q : ℕ) (X Y : Set V) : ℕ :=
  (@typesOver L V M k q X Y).ncard

end Lax185574.FirstOrderTypes
end

-- Lax185574.AtomicTypes
section
namespace Lax185574.AtomicTypes.PairType
end Lax185574.AtomicTypes.PairType

namespace Lax185574.AtomicTypes.PairType.adj
end Lax185574.AtomicTypes.PairType.adj

namespace Lax185574.AtomicTypes.PairType.eq
end Lax185574.AtomicTypes.PairType.eq

namespace Lax185574.AtomicTypes.PairType.nonAdj
end Lax185574.AtomicTypes.PairType.nonAdj

namespace Lax185574.AtomicTypes

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes

universe u

variable {V : Type u}

/-- `|ATypes^G(X/Y)|`: the number of atomic types over `Y`, in the graph
`G`, of the vertices of `X`. -/
noncomputable def atomicTypeCount (G : SimpleGraph V) (X Y : Set V) : ℕ :=
  @typeCountOver Language.graph V G.structure 1 0 X Y

end Lax185574.AtomicTypes
end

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

-- Lax185574.MatchedTuples
section
namespace Lax185574.MatchedTuples

open Lax185574.AtomicMatching Lax185574.AtomicTypes Lax185574.BipartiteGraphs

universe u v

/-- **Matchings, co-matchings and half-graphs.** A computable `Q` such
that a bipartite graph whose left side realizes more than `Q(ℓ)` atomic
types over the right side contains atomically matched `ℓ`-tuples, one
from each side. -/
axiom exists_atomicallyMatched :
    ∃ Q : ℕ → ℕ, Computable Q ∧
      ∀ (ℓ : ℕ) (L : Type u) (R : Type v) [Finite L] [Finite R] (E : L → R → Prop),
        Q ℓ < atomicTypeCount (bipartiteGraph E) (Set.range Sum.inl)
            (Set.range Sum.inr) →
          ∃ (a : Fin ℓ → L) (b : Fin ℓ → R),
            AtomicallyMatched (bipartiteGraph E) (Sum.inl ∘ a) (Sum.inr ∘ b)

end Lax185574.MatchedTuples
end

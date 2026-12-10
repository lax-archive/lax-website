-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability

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

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.FirstOrderTypes
section
namespace Lax185574
end Lax185574

namespace Lax185574.FirstOrderTypes
end Lax185574.FirstOrderTypes

namespace Lax185574.FirstOrderTypes.quantifierRank
end Lax185574.FirstOrderTypes.quantifierRank
end

-- Lax185574.AtomicTypes
section
namespace Lax185574.AtomicTypes

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes

universe u

variable {V : Type u}

/-- The three atomic types of a pair of vertices in a graph, the set Π. -/
inductive PairType
  /-- The type `x = y`. -/
  | eq
  /-- The type `x ≠ y ∧ E(x, y)`. -/
  | adj
  /-- The type `x ≠ y ∧ ¬E(x, y)`. -/
  | nonAdj
  deriving DecidableEq

open Classical in
/-- The atomic type of the pair `(u, v)` in the graph `G`. -/
noncomputable def pairType (G : SimpleGraph V) (u v : V) : PairType :=
  if u = v then .eq else if G.Adj u v then .adj else .nonAdj

/-- `atp(v/p̄)`, as an element of `Π^s`: its `i`-th component is the
atomic type of the pair `(v, pᵢ)`. -/
noncomputable def atomicTypeOver (G : SimpleGraph V) {s : ℕ} (p : Fin s → V)
    (v : V) : Fin s → PairType :=
  fun i => pairType G v (p i)

end Lax185574.AtomicTypes
end

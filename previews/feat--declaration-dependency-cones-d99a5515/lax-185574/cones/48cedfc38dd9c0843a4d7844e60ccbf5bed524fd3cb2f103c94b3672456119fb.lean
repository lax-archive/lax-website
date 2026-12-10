-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.ModelTheory.Basic

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The induced substructure `A[B]` of a relational structure: the
relations of `A`, restricted to `B`. -/
@[implicit_reducible]
def induced [L.IsRelational] (B : Set V) : L.Structure B where
  funMap f := isEmptyElim f
  RelMap R x := Structure.RelMap R (fun i => (x i : V))

end Lax185574.GaifmanGraph
end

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

/-- `C` is the edge set of a cycle of `G` of some length `n ≥ 1`: there are
pairwise distinct vertices `v 0, …, v (n - 1)` and pairwise distinct edges
`e 0, …, e (n - 1)` such that `e i` links `v i` and `v (i + 1)`, with indices
taken modulo `n`, and `C` consists of these edges. Its length is `C.encard`. -/
def IsCycle (G : Graph α β) (C : Set β) : Prop :=
  ∃ n : ℕ, 0 < n ∧ ∃ (v : ZMod n → α) (e : ZMod n → β),
    Function.Injective v ∧ Function.Injective e ∧
    (∀ i, G.IsLink (e i) (v i) (v (i + 1))) ∧ Set.range e = C

end Lax630294.SpanningStructures
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax490680.Transversal
section
namespace Lax490680.Transversal

/-- The order of the quantifiers allows the independent set to depend on the set to avoid. -/
def HitsMax {V : Type*} [Fintype V] (G : SimpleGraph V) (P : Finset V) : Prop :=
  ∀ I : Finset V, G.IsIndepSet (↑I : Set V) → I.card = G.indepNum → ¬ Disjoint I P

end Lax490680.Transversal
end

-- Lax490680.Endpoint
section
namespace Lax490680.Endpoint

open Lax490680.Transversal

axiom endpoint {V : Type} [Fintype V] (G : SimpleGraph V) [Nonempty V] :
    ∃ P : Finset V, HitsMax G P ∧
      P.card ≤ (Fintype.card V + 1 - 2 * G.indepNum) + 1

end Lax490680.Endpoint
end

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

-- Lax490680.Dyadic
section
namespace Lax490680.Dyadic

open Lax490680.Transversal

axiom dyadic :
    ∃ A F : ℕ, ∀ j : ℕ, ∀ c : ℝ, 0 < c → c + (1/2)^j ≤ 1/2 →
      ∀ N k : ℕ, 1 ≤ k → (k : ℝ) ≤ c*N →
      ∃ (V : Type) (_ : Fintype V) (G : SimpleGraph V),
        Fintype.card V = N ∧ G.indepNum = k ∧
        ∀ P, HitsMax G P → N ≤ 2^((A+j)^F) * P.card

end Lax490680.Dyadic
end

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

-- Lax490680.Density
section
namespace Lax490680.Density

open Lax490680.Transversal

axiom at_density {c : ℝ} (pos : 0 < c) (small : c < 1 / 2) :
    ∃ b : ℝ, 0 < b ∧ ∃ N₀ : ℕ, ∀ N ≥ N₀,
      ∃ (V : Type) (_ : Fintype V) (G : SimpleGraph V),
        Fintype.card V = N ∧ c*N < G.indepNum ∧ (G.indepNum : ℝ) ≤ c*N+1 ∧
        ∀ P, HitsMax G P → b*N ≤ P.card

end Lax490680.Density
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax490680.Conjecture
section
namespace Lax490680.Conjecture

axiom counterexample {c : ℝ} (pos : 0 < c) (small : c < 1 / 2) :
    ¬ (∀ ε : ℝ, 0 < ε → ∃ N₀ : ℕ, ∀ N ≥ N₀,
        ∀ (V : Type) [Fintype V] (G : SimpleGraph V), Fintype.card V = N →
          c*N ≤ G.cliqueNum →
          ∃ P : Finset V, (P.card : ℝ) ≤ ε*N ∧
            ∀ K : Finset V, G.IsClique (↑K : Set V) → K.card = G.cliqueNum → ¬ Disjoint K P)

end Lax490680.Conjecture
end

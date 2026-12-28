-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique

-- Lax560391.EdgeCliqueCovering
section
namespace Lax560391.EdgeCliqueCovering

structure EdgeCliqueCovering {V : Type} [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) where
  cliques : Fin k → Finset V
  isClique : ∀ i, ∀ u ∈ cliques i, ∀ v ∈ cliques i, u ≠ v → G.Adj u v
  covers : ∀ ⦃u v⦄, G.Adj u v → ∃ i, u ∈ cliques i ∧ v ∈ cliques i

end Lax560391.EdgeCliqueCovering
end

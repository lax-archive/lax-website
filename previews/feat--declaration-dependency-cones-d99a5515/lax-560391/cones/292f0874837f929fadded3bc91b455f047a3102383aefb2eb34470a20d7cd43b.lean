-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Order.Lattice.Nat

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

-- Lax560391.EdgeCliqueCover
section
namespace Lax560391.EdgeCliqueCover

/-- `k` indexed cliques cover every edge of `G`. Repeated or empty cliques
are harmless because the minimum index count is taken. -/
def HasEdgeCliqueCoverAtMost {V : Type} [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) : Prop :=
  Nonempty (Lax560391.EdgeCliqueCovering.EdgeCliqueCovering G k)

noncomputable def edgeCliqueCover {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasEdgeCliqueCoverAtMost G k}

end Lax560391.EdgeCliqueCover
end

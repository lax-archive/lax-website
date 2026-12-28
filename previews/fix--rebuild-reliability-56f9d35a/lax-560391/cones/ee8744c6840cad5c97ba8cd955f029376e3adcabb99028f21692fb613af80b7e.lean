-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Order.Lattice.Nat

-- Lax560391.BoxRepresentation
section
namespace Lax560391.BoxRepresentation

structure BoxRepresentation {V : Type} (G : SimpleGraph V) (k : ℕ) where
  lo : V → Fin k → ℝ
  hi : V → Fin k → ℝ
  nonempty : ∀ v i, lo v i ≤ hi v i
  represents : ∀ u v, u ≠ v →
    (G.Adj u v ↔ ∀ i, lo u i ≤ hi v i ∧ lo v i ≤ hi u i)

end Lax560391.BoxRepresentation
end

-- Lax560391.Boxicity
section
namespace Lax560391.Boxicity

/-- An intersection representation by nonempty closed `k`-dimensional
axis-parallel boxes. -/
def HasBoxicityAtMost {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  Nonempty (Lax560391.BoxRepresentation.BoxRepresentation G k)

noncomputable def boxicity {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasBoxicityAtMost G k}

end Lax560391.Boxicity
end

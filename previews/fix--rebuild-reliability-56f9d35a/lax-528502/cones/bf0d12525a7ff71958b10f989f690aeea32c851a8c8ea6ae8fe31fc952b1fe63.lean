-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat

-- Lax528502.ChainCuts
section
namespace Lax528502.ChainCuts

variable {V : Type} [Fintype V] [DecidableEq V]

/-- The outside vertices with a large independent set of neighbors inside. -/
noncomputable def heavy (G : SimpleGraph V) (X : Finset V) (k : ℕ) : Finset V := by
  classical
  exact Xᶜ.filter fun v => ∃ A ⊆ X, G.IsIndepSet (A : Set V) ∧ k < A.card ∧ ∀ a ∈ A, G.Adj a v

/-- Inside endpoints of cut edges with an outside endpoint outside H. -/
noncomputable def inside (G : SimpleGraph V) (X : Finset V) (k : ℕ) : Finset V := by
  classical
  exact X.filter fun u => ∃ v ∉ X, v ∉ heavy G X k ∧ G.Adj u v

end Lax528502.ChainCuts
end

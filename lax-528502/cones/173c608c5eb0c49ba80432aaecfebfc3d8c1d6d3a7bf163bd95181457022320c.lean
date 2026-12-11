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

/-- For each chain and outside vertex, specify its neighbors on the inside. -/
structure Cover (G : SimpleGraph V) (X : Finset V) (r : ℕ) where
  neighbors : Fin r → V → Finset V
  sound : ∀ j v u, u ∈ neighbors j v → u ∈ X ∧ v ∉ X ∧ G.Adj u v
  nested : ∀ j v w, neighbors j v ⊆ neighbors j w ∨ neighbors j w ⊆ neighbors j v
  covers : ∀ u ∈ X, ∀ v ∉ X, G.Adj u v → ∃ j, u ∈ neighbors j v

end Lax528502.ChainCuts
end

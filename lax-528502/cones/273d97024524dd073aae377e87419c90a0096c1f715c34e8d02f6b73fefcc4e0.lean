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

/-- The neighborhoods of vertices of Y in X are linearly ordered by inclusion. -/
def ChainOn (G : SimpleGraph V) (X Y : Finset V) : Prop :=
  ∀ y ∈ Y, ∀ z ∈ Y,
    (∀ x ∈ X, G.Adj x y → G.Adj x z) ∨ (∀ x ∈ X, G.Adj x z → G.Adj x y)

end Lax528502.ChainCuts
end

-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax366914.NodeKayles
section
namespace Lax366914.NodeKayles

open scoped Classical

variable {V : Type}

/-- The surviving vertices after choosing a legal vertex v. -/
noncomputable def move (G : SimpleGraph V) (S : Finset V) (v : V) : Finset V :=
  S.filter fun w => w ≠ v ∧ ¬ G.Adj v w

end Lax366914.NodeKayles
end

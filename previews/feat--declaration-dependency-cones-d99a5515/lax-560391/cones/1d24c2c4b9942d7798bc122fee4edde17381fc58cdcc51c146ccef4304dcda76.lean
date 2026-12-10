-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.Set.Card
import Mathlib.Order.Lattice.Nat

-- Lax560391.VertexIntegrity
section
namespace Lax560391.VertexIntegrity

/-- Deleting `S` leaves no component larger than `k - |S|`. -/
def HasVertexIntegrityAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ S : Set V, S.ncard ≤ k ∧
    ∀ C : (G.induce Sᶜ).ConnectedComponent,
      S.ncard + C.supp.ncard ≤ k

/-- The minimum of deletion-set size plus largest remaining component size. -/
noncomputable def vertexIntegrity {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasVertexIntegrityAtMost G k}

end Lax560391.VertexIntegrity
end

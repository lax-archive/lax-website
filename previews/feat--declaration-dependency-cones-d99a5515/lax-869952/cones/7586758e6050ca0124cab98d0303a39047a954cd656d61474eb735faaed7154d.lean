-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Data.Finset.Powerset

-- Lax869952.BlockGeometry
section
namespace Lax869952.BlockGeometry

variable {V : Type*} {G : SimpleGraph V}

/-- The induced two-connected vertex set, expressed in ambient walks. -/
structure TwoConnectedOn (G : SimpleGraph V) (S : Finset V) : Prop where
  card_ge_three : 3 ≤ S.card
  walk (z : V) {x y : V} (hx : x ∈ S) (hy : y ∈ S) (hxz : x ≠ z) (hyz : y ≠ z) :
    ∃ p : G.Walk x y, (∀ a ∈ p.support, a ∈ S) ∧ z ∉ p.support

/-- Maximality excludes bridge blocks. -/
structure IsBiconnectedBlock (G : SimpleGraph V) (S : Finset V) : Prop where
  twoConnected : TwoConnectedOn G S
  maximal (T : Finset V) : S ⊆ T → TwoConnectedOn G T → T ⊆ S

end Lax869952.BlockGeometry
end

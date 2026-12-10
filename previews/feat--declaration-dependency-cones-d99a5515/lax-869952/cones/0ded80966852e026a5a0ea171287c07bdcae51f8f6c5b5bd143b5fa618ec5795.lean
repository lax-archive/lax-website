-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Data.Finset.Powerset

-- Lax869952.BlockGeometry
section
namespace Lax869952.BlockGeometry.IsBiconnectedBlock
end Lax869952.BlockGeometry.IsBiconnectedBlock

namespace Lax869952.BlockGeometry.TwoConnectedOn
end Lax869952.BlockGeometry.TwoConnectedOn

namespace Lax869952.BlockGeometry

variable {V : Type*} {G : SimpleGraph V}

def FirstEntryInto (S : Finset V) {x y : V} (p : G.Walk x y) : Prop :=
  ∀ a ∈ p.support, a ∈ S → a = y

noncomputable def blockAttachment {n : ℕ} (G : SimpleGraph (Fin n))
    (S : Finset (Fin n)) (v : Fin n) : Finset (Fin n) := by
  classical
  exact Finset.univ.filter (fun x => ∃ p : G.Walk x v, FirstEntryInto S p)

end Lax869952.BlockGeometry
end

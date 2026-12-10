-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Topology.Constructions.SumProd

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings.Diagram
end Lax919488.FacePairings.Diagram

namespace Lax919488.FacePairings.Side
end Lax919488.FacePairings.Side

namespace Lax919488.FacePairings.Diagram.Gluing
end Lax919488.FacePairings.Diagram.Gluing

namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

abbrev Simplex (d : ℕ) := stdSimplex ℝ (Corner d)

/-- Reindex the barycentric coordinates by a vertex permutation. -/
def reindex {d : ℕ} (σ : Equiv.Perm (Corner d)) (x : Simplex d) : Simplex d :=
  ⟨fun i => x.val (σ.symm i), fun _ => x.property.1 _, (σ.symm.sum_comp _).trans x.property.2⟩

end Lax919488.FacePairings
end

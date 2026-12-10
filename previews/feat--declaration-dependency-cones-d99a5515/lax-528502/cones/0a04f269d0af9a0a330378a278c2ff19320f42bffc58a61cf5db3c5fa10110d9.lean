-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax228581.Treewidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.Treewidth
end Lax228581.Treewidth

namespace Lax228581.Treewidth.TreeDecomposition
end Lax228581.Treewidth.TreeDecomposition
end

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax528502.ContractionInput
section
namespace Lax528502
end Lax528502

namespace Lax528502.ContractionInput
end Lax528502.ContractionInput
end

-- Lax528502.TreeIndependence
section
namespace Lax528502.TreeIndependence

open Lax228581.Treewidth

variable {V : Type} [DecidableEq V]

/-- Exclusion of an induced complete bipartite graph with both sides of size t. -/
def InducedBicliqueFree (G : SimpleGraph V) (t : ℕ) : Prop :=
  ¬ ∃ A B : Finset V, A.card = t ∧ B.card = t ∧ Disjoint A B ∧
    G.IsIndepSet (A : Set V) ∧ G.IsIndepSet (B : Set V) ∧
    ∀ a ∈ A, ∀ b ∈ B, G.Adj a b

end Lax528502.TreeIndependence
end

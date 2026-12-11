-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Basic

-- Lax271696.GraphEncoding
section
namespace Lax271696.GraphEncoding
end Lax271696.GraphEncoding
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax808846.RamComputes
section
namespace Lax808846.RamComputes
end Lax808846.RamComputes
end

-- Lax271696.ConnectedComponents
section
namespace Lax271696.ConnectedComponents

open Lax808846.Ram Lax808846.RamComputes Lax271696.GraphEncoding

/-- The label of a vertex: the least vertex of its connected
component. -/
noncomputable def label {n : ℕ} (G : SimpleGraph (Fin n)) (v : Fin n) : ℕ :=
  sInf (Fin.val '' {u : Fin n | G.Reachable u v})

/-- The component labelling of a graph: the labels of all vertices, in
vertex order. -/
noncomputable def ccLabels {n : ℕ} (G : SimpleGraph (Fin n)) : List ℕ :=
  List.ofFn (label G)

end Lax271696.ConnectedComponents
end
